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
        WEA_HOST   : IN STD_LOGIC_VECTOR(0 downto 0);
        ADDRA_HOST : IN STD_LOGIC_VECTOR(7 downto 0);
        COEFF_IN   : in std_logic_vector(31 downto 0);
        RESET      : in  std_logic;
        CLK        : in  std_logic;
        ND         : in  std_logic;
        DIN_IQ     : in  std_logic_vector(47 downto 0);
        RDY        : out std_logic;
        DOUT_IQ    : out std_logic_vector(47 downto 0)
    );
end ComplexFir;

architecture Behavioral of ComplexFir is

    constant addr_bits : integer :=  integer(ceil(log2(real(N_coeffs))));
    

    signal rdy_REAL, rdy_IMAG : std_logic;
    
    constant bits : integer := 24;
    constant MSB : integer := 90;
    constant LSB : integer := 42;
    
    signal XrHr : std_logic_vector(bits - 1 downto 0);
    signal XiHr : std_logic_vector(bits - 1 downto 0);
    signal XrHi : std_logic_vector(bits - 1 downto 0);
    signal XiHi : std_logic_vector(bits - 1 downto 0);
    
    signal firs_rdy : std_logic;
    signal I_filt, Q_filt : std_logic_vector(bits - 1 downto 0);
    
    
    -- Puertos de entrada/salida para la parte real de los coeficientes
    signal s_axis_data_tvalid_real              : STD_LOGIC;
    signal s_axis_data_tready_real              : STD_LOGIC;
    signal s_axis_data_tdata_real               : STD_LOGIC_VECTOR(47 DOWNTO 0);
    signal s_axis_config_tvalid_real            : STD_LOGIC;
    signal s_axis_config_tready_real            : STD_LOGIC;
    signal s_axis_config_tdata_real             : STD_LOGIC_VECTOR(7 DOWNTO 0);
    signal s_axis_reload_tvalid_real            : STD_LOGIC;
    signal reload_tready_real                   : STD_LOGIC;
    signal s_axis_reload_tlast_real             : STD_LOGIC;
    signal s_axis_reload_tdata_real             : STD_LOGIC_VECTOR(15 DOWNTO 0);
    signal m_axis_data_tvalid_real              : STD_LOGIC;
    signal m_axis_data_tdata_real               : STD_LOGIC_VECTOR(95 DOWNTO 0);
    signal event_s_reload_tlast_missing_real    : STD_LOGIC;
    signal event_s_reload_tlast_unexpected_real : STD_LOGIC;
    
    -- Puertos de entrada/salida para la parte imaginaria de los coeficientes
    signal s_axis_data_tvalid_imag              : STD_LOGIC;
    signal s_axis_data_tready_imag              : STD_LOGIC;
    signal s_axis_data_tdata_imag               : STD_LOGIC_VECTOR(47 DOWNTO 0);
    signal s_axis_config_tvalid_imag            : STD_LOGIC;
    signal s_axis_config_tready_imag            : STD_LOGIC;
    signal s_axis_config_tdata_imag             : STD_LOGIC_VECTOR(7 DOWNTO 0);
    signal s_axis_reload_tvalid_imag            : STD_LOGIC;
    signal reload_tready_imag                   : STD_LOGIC;
    signal s_axis_reload_tlast_imag             : STD_LOGIC;
    signal s_axis_reload_tdata_imag             : STD_LOGIC_VECTOR(15 DOWNTO 0);
    signal m_axis_data_tvalid_imag              : STD_LOGIC;
    signal m_axis_data_tdata_imag               : STD_LOGIC_VECTOR(95 DOWNTO 0);
    signal event_s_reload_tlast_missing_imag    : STD_LOGIC;
    signal event_s_reload_tlast_unexpected_imag : STD_LOGIC;
    
    signal coeff_out : std_logic_vector(31 downto 0);
    
    signal wea_tap : std_logic_vector(0 downto 0);
    signal host_2_pl : std_logic;
    
    type fsm_type is (IDLE, WAIT_HOST, LOADING_COEFS_RAM, LOADING_COEFS_FIR,
                      WAITING_CONFIG, SETTING_CONFIG, CHECK_COEFFS, WORKING);
    signal fsm_actual, fsm_next : fsm_type;
    
    signal ena_cnt_addr, loading_last : std_logic;
    signal addra_mux, addr_pl : std_logic_vector(7 downto 0);
    
    signal real_impulse_response : std_logic_vector(47 downto 0);
    signal imag_impulse_response : std_logic_vector(47 downto 0);
    
    signal s_axis_data_tvalid : std_logic;
    signal config_tvalid, s_axis_config_tvalid : std_logic;
    
    signal s_axis_config_tdata : std_logic_vector(7 downto 0);
    
    signal s_axis_data_tlast   : std_logic;
    signal s_axis_reload_tvalid : std_logic;
    signal s_axis_reload_tlast  : std_logic;
    
    SIGNAL nd_tap : std_logic;
    
    
    signal clka      : std_logic;
    signal rsta      : std_logic;
    signal ena       : std_logic;
    signal wea       : std_logic_vector(3 downto 0);
    signal addra     : std_logic_vector(15 downto 0);
    signal dina      : std_logic_vector(31 downto 0);
    signal douta     : std_logic_vector(31 downto 0);
    signal clkb      : std_logic;
    signal rstb      : std_logic;
    signal enb       : std_logic;
    signal web       : std_logic_vector(3 downto 0);
    signal addrb     : std_logic_vector(15 downto 0);
    signal dinb      : std_logic_vector(31 downto 0);
    signal doutb     : std_logic_vector(31 downto 0);
    signal rsta_busy : std_logic;
    signal rstb_busy : std_logic;
    
begin

    -- Ram para guardar/leer los coeficientes con mapeo AXI 
    fir_coeffs : ram_coeffs
    port map
    (
        clka      => clka      ,
        rsta      => rsta      ,
        ena       => ena       ,
        wea       => wea       ,
        addra     => addra     ,
        dina      => dina      ,
        douta     => douta     ,
        clkb      => clkb      ,
        rstb      => rstb      ,
        enb       => enb       ,
        web       => web       ,
        addrb     => addrb     ,
        dinb      => dinb      ,
        doutb     => doutb     ,
        rsta_busy => rsta_busy ,
        rstb_busy => rstb_busy 
    );
    
    fir_real_inst : fir_reload
    port map
    (
        aclk                            => CLK                                 ,
        s_axis_data_tvalid              => s_axis_data_tvalid                  ,
        s_axis_data_tready              => s_axis_data_tready_real             ,
        s_axis_data_tdata               => s_axis_data_tdata_real              ,
        -- s_axis_data_tlast               => s_axis_data_tlast                ,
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
    
    fir_imag_inst : fir_reload
    port map
    (
        aclk                            => CLK                                 ,
        s_axis_data_tvalid              => s_axis_data_tvalid                  ,
        s_axis_data_tready              => s_axis_data_tready_imag             ,
        s_axis_data_tdata               => s_axis_data_tdata_imag              ,
        -- s_axis_data_tlast               => s_axis_data_tlast                   ,
        s_axis_config_tvalid            => s_axis_config_tvalid                ,
        s_axis_config_tready            => s_axis_config_tready_imag           ,
        s_axis_config_tdata             => x"00"                               ,
        s_axis_reload_tvalid            => s_axis_reload_tvalid                ,
        s_axis_reload_tready            => reload_tready_imag           ,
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
            wea_tap <= WEA_HOST;
            if wea_tap(0) = '1' and WEA_HOST(0) = '0' then
                host_2_pl <= '1';
            else
                host_2_pl <= '0';
            end if;
        end if;
    end process;
    
    process(CLK)
    begin
        if CLK'event and CLK = '1' then
            fsm_actual <= fsm_next;
        end if;
    end process;
    
    process(RESET, fsm_actual, WEA_HOST, host_2_pl, loading_last, ND, 
            reload_tready_real, reload_tready_imag)
    begin
        case fsm_actual is
            when IDLE =>
                if RESET = '0' then
                    fsm_next <= WAIT_HOST;
                end if;
            when WAIT_HOST =>
                if WEA_HOST(0) = '1' then
                    fsm_next <= LOADING_COEFS_RAM;
                end if;
            when LOADING_COEFS_RAM =>
                if host_2_pl = '1' then
                    fsm_next <= LOADING_COEFS_FIR;
                end if;
            when LOADING_COEFS_FIR =>
                if loading_last = '1' then
                    fsm_next <= SETTING_CONFIG;
                end if;
            when SETTING_CONFIG =>
                fsm_next <= WAITING_CONFIG;
            when WAITING_CONFIG =>
                if reload_tready_real = '1' and reload_tready_imag = '1' then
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
    
    process(fsm_actual, ADDRA_HOST, addr_pl, WEA_HOST, ND, DIN_IQ)
    begin
        case fsm_actual is
            when IDLE =>
                addra_mux <= (others => '0');
                ena_cnt_addr <= '0';
                s_axis_data_tdata_real <= (others => '0');
                s_axis_data_tdata_imag <= (others => '0');
                s_axis_data_tvalid <= '0';
                config_tvalid <= '0';
            when WAIT_HOST =>
                addra_mux <= (others => '0');
                ena_cnt_addr <= '0';
                s_axis_data_tdata_real <= (others => '0');
                s_axis_data_tdata_imag <= (others => '0');
                s_axis_data_tvalid <= '0';
                config_tvalid <= '0'; 
            when LOADING_COEFS_RAM =>
                addra_mux <= ADDRA_HOST;
                ena_cnt_addr <= '0';
                s_axis_data_tdata_real <= (others => '0');
                s_axis_data_tdata_imag <= (others => '0');
                s_axis_data_tvalid <= '0';
                config_tvalid <= '0';
            when LOADING_COEFS_FIR =>
                addra_mux <= addr_pl;
                ena_cnt_addr <= '1';
                s_axis_data_tdata_real <= (others => '0');
                s_axis_data_tdata_imag <= (others => '0');
                s_axis_data_tvalid <= '0';
                config_tvalid <= '0';
            when SETTING_CONFIG =>
                addra_mux <= (others => '1');
                ena_cnt_addr <= '0';
                s_axis_data_tdata_real <= (others => '0');
                s_axis_data_tdata_imag <= (others => '0');
                s_axis_data_tvalid <= '0';
                config_tvalid <= '1';
            when WAITING_CONFIG =>
                addra_mux <= (others => '1');
                ena_cnt_addr <= '0';
                s_axis_data_tdata_real <= (others => '0');
                s_axis_data_tdata_imag <= (others => '0');
                s_axis_data_tvalid <= ND;
                config_tvalid <= '0';
            when WORKING =>
                addra_mux <= (others => '0');
                ena_cnt_addr <= '0';
                s_axis_data_tdata_real <= DIN_IQ;
                s_axis_data_tdata_imag <= DIN_IQ;
                s_axis_data_tvalid <= ND;
                config_tvalid <= '0';
            when others =>
                addra_mux <= (others => '0');
                ena_cnt_addr <= '0';
                s_axis_data_tdata_real <= (others => '0');
                s_axis_data_tdata_imag <= (others => '0');
                s_axis_data_tvalid <= '0';
                config_tvalid <= '0';
        end case;
    end process;
    
    process(CLK)
    begin
        if CLK'event and CLK = '1' then
            if RESET = '1' then
                addr_pl <= (others => '0');
                loading_last <= '0';
            else
                -- Se rellenan todas las posiciones de memoria
                if ena_cnt_addr = '1' then
                    if addr_pl < std_logic_vector(to_signed(N_coeffs - 1, addr_bits)) then
                        addr_pl <= std_logic_vector(unsigned(addr_pl) + 1);
                    end if;
                end if;
                -- Se comprueba que se trata del ultimo coeficiente
                if addr_pl = std_logic_vector(to_signed(N_coeffs - 2, addr_bits)) then
                    loading_last <= '1';
                else
                    loading_last <= '0';
                end if; 
            end if;
        end if;
    end process;
    
    s_axis_reload_tdata_real <= coeff_out(31 downto 16);
    s_axis_reload_tdata_imag <= coeff_out(15 downto 0);
    process(CLK)
    begin
        if CLK'event and CLK = '1' then
            s_axis_reload_tlast <= loading_last;
            s_axis_reload_tvalid <= ena_cnt_addr;
            s_axis_config_tvalid <= config_tvalid;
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
