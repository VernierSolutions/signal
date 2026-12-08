----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 30.08.2023 09:45:38
-- Design Name: 
-- Module Name: ComplexFir - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------

library teltronic;
use teltronic.Hw_ComplexFir.all;



library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.math_real.all;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity ComplexFir is
    Generic 
    (
        N_coeffs : integer := 100
    );
    Port 
    ( 
        -- AXI BRAM Single port controller, latency 1, 32b width, 1024 depth
        BRAM_CLK_A    : in  std_logic;
        BRAM_RST_A    : in  std_logic;
        BRAM_EN_A     : in  std_logic;
        BRAM_WE_A     : in  std_logic_vector(3  downto 0);
        BRAM_ADDR_A   : in  std_logic_vector(11  downto 0);
        BRAM_WRDATA_A : in  std_logic_vector(31 downto 0);
        BRAM_RDDATA_A : out std_logic_vector(31 downto 0);
        HOST_2_PL     : in  std_logic;
        
        -- Senyales del BPF
        RESET         : in  std_logic;
        CLK           : in  std_logic;
        ND            : in  std_logic;
        DIN_IQ        : in  std_logic_vector(47 downto 0);
        FIR_ENA       : out std_logic;
        RDY           : out std_logic;
        DOUT_IQ       : out std_logic_vector(47 downto 0)
    );
end ComplexFir;

architecture Behavioral of ComplexFir is

    constant stop_impulse     : integer := N_coeffs * 3;
    signal   cnt_imp_response : integer range 0 to stop_impulse;
    
    constant bits : integer := 24;
    constant MSB  : integer := 86; -- 85;
    constant LSB  : integer := 38; -- 37;
    
    -- Xr: I, Xi: Q, Hr: Filtro real, Hi: Filtro imaginario
    signal XrHr : std_logic_vector(bits - 1 downto 0); -- (1) --> conv(I, Hr)
    signal XiHr : std_logic_vector(bits - 1 downto 0); -- (2) --> conv(Q, Hr)
    signal XrHi : std_logic_vector(bits - 1 downto 0); -- (3) --> conv(I, Hi)
    signal XiHi : std_logic_vector(bits - 1 downto 0); -- (4) --> conv(Q, Hi)
    
    -- y(t) = ((1) - (4))(t) + j{((3) + (2)(t))}
    --      = I_filt(t) + jQ_filt(t)
    signal I_filt, Q_filt : std_logic_vector(bits - 1 downto 0);
    signal firs_rdy : std_logic;
    
    -- Puertos de entrada/salida para la parte real de los coeficientes
    signal s_axis_data_tready_real              : STD_LOGIC;
    signal s_axis_data_tdata_real               : STD_LOGIC_VECTOR(47 DOWNTO 0);
    signal s_axis_config_tready_real            : STD_LOGIC;
    signal reload_tready_real                   : STD_LOGIC;
    signal s_axis_reload_tdata_real             : STD_LOGIC_VECTOR(15 DOWNTO 0);
    signal m_axis_data_tvalid_real              : STD_LOGIC;
    signal m_axis_data_tdata_real               : STD_LOGIC_VECTOR(95 DOWNTO 0);
    signal event_s_reload_tlast_missing_real    : STD_LOGIC;
    signal event_s_reload_tlast_unexpected_real : STD_LOGIC;
    
    -- Puertos de entrada/salida para la parte imaginaria de los coeficientes
    signal s_axis_data_tready_imag              : STD_LOGIC;
    signal s_axis_data_tdata_imag               : STD_LOGIC_VECTOR(47 DOWNTO 0);
    signal s_axis_config_tready_imag            : STD_LOGIC;
    signal reload_tready_imag                   : STD_LOGIC;
    signal s_axis_reload_tdata_imag             : STD_LOGIC_VECTOR(15 DOWNTO 0);
    signal m_axis_data_tvalid_imag              : STD_LOGIC;
    signal m_axis_data_tdata_imag               : STD_LOGIC_VECTOR(95 DOWNTO 0);
    signal event_s_reload_tlast_missing_imag    : STD_LOGIC;
    signal event_s_reload_tlast_unexpected_imag : STD_LOGIC;
    
    -- Puertos de entrada/salida comunes entre el filtro real e imaginario
    signal s_axis_data_tvalid   : std_logic;
    signal s_axis_data_tlast    : std_logic;
    signal s_axis_reload_tvalid : std_logic;
    signal s_axis_reload_tlast  : std_logic;
    signal config_tvalid        : std_logic; 
    signal s_axis_config_tvalid : std_logic;
    
    -- Puertos de entrada/salida de la memoria AXI para controlar carga de coeffs desde el micro
    signal rsta_busy : STD_LOGIC;
    signal rstb_busy : STD_LOGIC;
    signal addr_pl : std_logic_vector(9 downto 0);
    signal coeff_out : std_logic_vector(31 downto 0);
    
    signal mem_rdy, host_2_pl_tap : std_logic;
    
    type fsm_type is (IDLE, WAIT_HOST, LOADING_COEFS_RAM, LOADING_COEFS_FIR,
                      WAITING_CONFIG, SETTING_CONFIG, DRIVE_IMPULSE, GET_IMPULSE_RESPONSE, WORKING);
    signal fsm_actual, fsm_next : fsm_type;
   
    signal ena_cnt_addr, loading_last : std_logic;
    signal ena_cnt_ires, ires_last    : std_logic;
    
    signal nd_tap : std_logic;
    signal web : std_logic_vector(3 downto 0);
    signal enb : std_logic;
    
    attribute MARK_DEBUG : string;
    attribute MARK_DEBUG of BRAM_RST_A : signal is "TRUE";
    attribute MARK_DEBUG of BRAM_EN_A : signal is "TRUE";
    attribute MARK_DEBUG of BRAM_WE_A : signal is "TRUE";
    attribute MARK_DEBUG of BRAM_ADDR_A : signal is "TRUE";
    attribute MARK_DEBUG of BRAM_WRDATA_A : signal is "TRUE";
    attribute MARK_DEBUG of HOST_2_PL : signal is "TRUE";
    attribute MARK_DEBUG of addr_pl : signal is "TRUE";
    attribute MARK_DEBUG of enb : signal is "TRUE";
    attribute MARK_DEBUG of coeff_out : signal is "TRUE";
    attribute MARK_DEBUG of FIR_ENA : signal is "TRUE";
    
begin

    -- Ram para guardar/leer los coeficientes con mapeo AXI 
    fir_coeffs : mem_coeffs
    port map
    (
        clka      => BRAM_CLK_A    ,
        rsta      => BRAM_RST_A    ,
        ena       => BRAM_EN_A     ,
        wea       => BRAM_WE_A     ,
        addra     => BRAM_ADDR_A(11 downto 2) ,
        dina      => BRAM_WRDATA_A ,
        douta     => BRAM_RDDATA_A ,
        clkb      => CLK           ,
        rstb      => RESET         ,
        enb       => enb           ,
        web       => x"0"          ,
        dinb      => (others => '0'),
        addrb     => addr_pl       ,
        doutb     => coeff_out     ,
        rsta_busy => rsta_busy     ,
        rstb_busy => rstb_busy 
    );
    
    bpf_real : bpf
    port map
    (
        aclk                            => CLK                                 ,
        s_axis_data_tvalid              => s_axis_data_tvalid                  ,
        s_axis_data_tready              => s_axis_data_tready_real             ,
        s_axis_data_tdata               => s_axis_data_tdata_real              ,
        s_axis_config_tvalid            => s_axis_config_tvalid                ,
        s_axis_config_tready            => s_axis_config_tready_real           ,
        s_axis_config_tdata             => x"00"                               ,
        s_axis_reload_tvalid            => s_axis_reload_tvalid                ,
        s_axis_reload_tready            => reload_tready_real                  ,
        s_axis_reload_tlast             => s_axis_reload_tlast                 ,
        s_axis_reload_tdata             => s_axis_reload_tdata_real            ,
        m_axis_data_tvalid              => m_axis_data_tvalid_real             ,
        m_axis_data_tdata               => m_axis_data_tdata_real              ,
        event_s_reload_tlast_missing    => event_s_reload_tlast_missing_real   ,
        event_s_reload_tlast_unexpected => event_s_reload_tlast_unexpected_real
    );
    
    bpf_imag : bpf
    port map
    (
        aclk                            => CLK                                 ,
        s_axis_data_tvalid              => s_axis_data_tvalid                  ,
        s_axis_data_tready              => s_axis_data_tready_imag             ,
        s_axis_data_tdata               => s_axis_data_tdata_imag              ,
        s_axis_config_tvalid            => s_axis_config_tvalid                ,
        s_axis_config_tready            => s_axis_config_tready_imag           ,
        s_axis_config_tdata             => x"00"                               ,
        s_axis_reload_tvalid            => s_axis_reload_tvalid                ,
        s_axis_reload_tready            => reload_tready_imag                  ,
        s_axis_reload_tlast             => s_axis_reload_tlast                 ,
        s_axis_reload_tdata             => s_axis_reload_tdata_imag            ,
        m_axis_data_tvalid              => m_axis_data_tvalid_imag             ,
        m_axis_data_tdata               => m_axis_data_tdata_imag              ,
        event_s_reload_tlast_missing    => event_s_reload_tlast_missing_imag   ,
        event_s_reload_tlast_unexpected => event_s_reload_tlast_unexpected_imag
    );
    
    -- Proceso para comprobar que el micro ha terminado de cargar los pesos
    process(CLK)
    begin
        if CLK'event and CLK = '1' then
            host_2_pl_tap <= HOST_2_PL;
            if host_2_pl_tap = '1' and HOST_2_PL = '0' then
                mem_rdy <= '1';
            else
                mem_rdy <= '0';
            end if;
        end if;
    end process;
    
    process(CLK)
    begin
        if CLK'event and CLK = '1' then
            fsm_actual <= fsm_next;
        end if;
    end process;
    
    process(RESET, fsm_actual, HOST_2_PL, mem_rdy, loading_last, ND, 
            reload_tready_real, reload_tready_imag, ires_last)
    begin
        fsm_next <= fsm_actual; 
        case fsm_actual is
            when IDLE =>
                if RESET = '0' then
                    fsm_next <= WAIT_HOST;
                end if;
            when WAIT_HOST =>
                if HOST_2_PL = '1' then
                    fsm_next <= LOADING_COEFS_RAM;
                end if;
            when LOADING_COEFS_RAM =>
                if mem_rdy = '1' then
                    fsm_next <= LOADING_COEFS_FIR;
                end if;
            when LOADING_COEFS_FIR =>
                if loading_last = '1' then
                    fsm_next <= SETTING_CONFIG;
                end if;
            when SETTING_CONFIG =>
                fsm_next <= WAITING_CONFIG;
            when WAITING_CONFIG =>
                    if ND = '1' then
                        fsm_next <= DRIVE_IMPULSE;
                    end if;
            when DRIVE_IMPULSE =>
                    if ND = '1' then
                        fsm_next <= GET_IMPULSE_RESPONSE;
                    end if;
            when GET_IMPULSE_RESPONSE =>
                if ires_last = '1' then
                    fsm_next <= WORKING;
                end if;
            when WORKING =>
                if RESET = '1' then
                    fsm_next <= IDLE;
                end if;
            when others =>
                fsm_next <= IDLE;
        end case;
    end process;
    
    process(fsm_actual, addr_pl, nd_tap, DIN_IQ)
    begin
        case fsm_actual is
            when IDLE =>
                enb <= '0';
                ena_cnt_addr <= '0';
                ena_cnt_ires <= '0';
                s_axis_data_tdata_real <= (others => '0');
                s_axis_data_tdata_imag <= (others => '0');
                s_axis_data_tvalid <= '0';
                config_tvalid <= '0';
                FIR_ENA <= '0';
            when WAIT_HOST =>
                enb <= '0';
                ena_cnt_addr <= '0';
                ena_cnt_ires <= '0';
                s_axis_data_tdata_real <= (others => '0');
                s_axis_data_tdata_imag <= (others => '0');
                s_axis_data_tvalid <= '0';
                config_tvalid <= '0';
                FIR_ENA <= '0';
            when LOADING_COEFS_RAM =>
                enb <= '0';
                ena_cnt_addr <= '0';
                ena_cnt_ires <= '0';
                s_axis_data_tdata_real <= (others => '0');
                s_axis_data_tdata_imag <= (others => '0');
                s_axis_data_tvalid <= '0';
                config_tvalid <= '0';
                FIR_ENA <= '0';
            when LOADING_COEFS_FIR =>
                enb <= '1';
                ena_cnt_ires <= '0';
                ena_cnt_addr <= '1';
                s_axis_data_tdata_real <= (others => '0');
                s_axis_data_tdata_imag <= (others => '0');
                s_axis_data_tvalid <= '0';
                config_tvalid <= '0';
                FIR_ENA <= '0';
            when SETTING_CONFIG =>
                enb <= '1';
                ena_cnt_addr <= '0';
                ena_cnt_ires <= '0';
                s_axis_data_tdata_real <= (others => '0');
                s_axis_data_tdata_imag <= (others => '0');
                s_axis_data_tvalid <= '0';
                config_tvalid <= '1';
                FIR_ENA <= '0';
            when WAITING_CONFIG =>
                enb <= '1';
                ena_cnt_addr <= '0';
                ena_cnt_ires <= '0';
                s_axis_data_tdata_real <= (others => '0');
                s_axis_data_tdata_imag <= (others => '0');
                s_axis_data_tvalid <= '0';
                config_tvalid <= '0';
                FIR_ENA <= '0';
            when DRIVE_IMPULSE =>
                enb <= '0';
                ena_cnt_addr <= '0';
                ena_cnt_ires <= '0';
                s_axis_data_tdata_real <= x"400000" & x"400000";
                s_axis_data_tdata_imag <= x"400000" & x"400000";
                s_axis_data_tvalid <= nd_tap;
                config_tvalid <= '0';
                FIR_ENA <= '0';
            when GET_IMPULSE_RESPONSE =>
                enb <= '0';
                ena_cnt_addr <= '0';
                ena_cnt_ires <= '1';
                s_axis_data_tdata_real <= (others => '0');
                s_axis_data_tdata_imag <= (others => '0');
                s_axis_data_tvalid <= nd_tap;
                config_tvalid <= '0';
                FIR_ENA <= '0';
            when WORKING =>
                enb <= '0';
                ena_cnt_addr <= '0';
                ena_cnt_ires <= '0';
                s_axis_data_tdata_real <= DIN_IQ;
                s_axis_data_tdata_imag <= DIN_IQ;
                s_axis_data_tvalid <= nd_tap;
                config_tvalid <= '0';
                FIR_ENA <= '1';
            when others =>
                enb <= '0';
                ena_cnt_addr <= '0';
                ena_cnt_ires <= '0';
                s_axis_data_tdata_real <= (others => '0');
                s_axis_data_tdata_imag <= (others => '0');
                s_axis_data_tvalid <= '0';
                config_tvalid <= '0';
                FIR_ENA <= '0';
        end case;
    end process;
    
    -- Contador para leer de la memoria ram que alberga los coeffs y cargarlos en el filtro
    process(CLK)
    begin
        if CLK'event and CLK = '1' then
            if RESET = '1' then
                addr_pl <= (others => '0');
                loading_last <= '0';
            else
                -- Se rellenan todas las posiciones de memoria
                if ena_cnt_addr = '1' then
                    if addr_pl < std_logic_vector(to_signed(N_coeffs - 1, 10)) then
                        addr_pl <= std_logic_vector(unsigned(addr_pl) + 1);
                    end if;
                end if;
                -- Se comprueba que se trata del ultimo coeficiente
                if addr_pl = std_logic_vector(to_signed(N_coeffs - 2, 10)) then
                    loading_last <= '1';
                else
                    loading_last <= '0';
                end if; 
            end if;
        end if;
    end process;
    
    -- Contador para leer completa la respuesta al impulso del filtro
    process(CLK)
    begin
        if CLK'event and CLK = '1' then
            if RESET = '1' then
                cnt_imp_response <= stop_impulse;
                ires_last <= '0';
            else
                if ena_cnt_ires = '1' and m_axis_data_tvalid_real = '1' then
                    if cnt_imp_response > 0  then
                        cnt_imp_response <= cnt_imp_response - 1;
                    end if;
                    -- Se comprueba que se trata del ultimo dato de salida de la respuesta al impulso
                    if cnt_imp_response = 1 then
                        ires_last <= '1';
                    else
                        ires_last <= '0';
                    end if; 
                end if;
            end if;
        end if;
    end process;
    
    -- Senyales reload de cada filtro
    s_axis_reload_tdata_real <= coeff_out(31 downto 16);
    s_axis_reload_tdata_imag <= coeff_out(15 downto 0);
    s_axis_reload_tvalid <= ena_cnt_addr;
    s_axis_reload_tlast <= loading_last;
    s_axis_config_tvalid <= config_tvalid;
    process(CLK)
    begin
        if CLK'event and CLK = '1' then
            nd_tap <= ND;
        end if;
    end process;
    
    
    firs_rdy <= m_axis_data_tvalid_real and m_axis_data_tvalid_imag;
    
    -- m_axis_data_REAL(92:48) --> Xr * Hr (1)
    XrHr <= m_axis_data_tdata_real(MSB downto MSB - (bits - 1));
    
    -- m_axis_data_REAL(47:0)  --> Xi * Hr (2)
    XiHr <= m_axis_data_tdata_real(LSB downto LSB - (bits - 1));
    
    -- m_axis_data_IMAG(92:48) --> Xr * Hi (3)
    XrHi <= m_axis_data_tdata_imag(MSB downto MSB - (bits - 1));
    
    -- m_axis_data_IMAG(47:0)  --> Xi * Hi (4)
    XiHi <= m_axis_data_tdata_imag(LSB downto LSB - (bits - 1));
    
    process(CLK)
    begin
        if CLK'event and CLK = '1' then
            RDY <= firs_rdy;
            if RESET = '1' then
                I_filt <= (others => '0');
                Q_filt <= (others => '0');
            else
                if firs_rdy = '1' then
                    -- y(t) = ((1) - (4))(t) + j{((3) + (2)(t))}
                    --      = I(t) + jQ(t)
                    I_filt <= std_logic_vector(signed(XrHr) - signed(XiHi));
                    Q_filt <= std_logic_vector(signed(XrHi) + signed(XiHr));
                end if;
            end if;
        end if;
    end process;
    
    DOUT_IQ <= I_filt & Q_filt;

end Behavioral;
