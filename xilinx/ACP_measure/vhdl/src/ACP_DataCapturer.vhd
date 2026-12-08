----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 18.08.2021 12:51:34
-- Design Name: 
-- Module Name: write_ram - Behavioral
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


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

use ieee.math_real.all;

entity ACP_DataCapturer is
    Port 
    (
        -- Se�ales para control del puerto B de la BRAM
        clk     : in  std_logic;
        reset   : in  std_logic;
        din     : in  std_logic_vector(63 downto 0);
        new_data : in std_logic;
        -- dout  : out std_logic_vector(31 downto 0);
        -- AXI BRAM Single port controller, latency 1, 32b width, 1024 depth
        BRAM_CLK_A    : in  std_logic;
        BRAM_RST_A    : in  std_logic;
        BRAM_EN_A     : in  std_logic;
        BRAM_WE_A     : in  std_logic_vector(7  downto 0);
        BRAM_ADDR_A   : in  std_logic_vector(10  downto 0);
        BRAM_WRDATA_A : in  std_logic_vector(63 downto 0);
        BRAM_RDDATA_A : out std_logic_vector(63 downto 0);
        -- Se�ales de control entre el micro y la FPGA
        gpi_ublaze : in  std_logic;
        leds8      : out std_logic_vector(7 downto 0) 
        -- gpo_ublaze : out std_logic
    );
end ACP_DataCapturer;

architecture Behavioral of ACP_DataCapturer is

    signal enb  : std_logic;
    -- signal addr : std_logic_vector(7  downto 0);
    signal addr : std_logic_vector(8  downto 0);
    signal web  : std_logic_vector(7  downto 0);
    signal rdin : std_logic_vector(63 downto 0);
    signal sdin : std_logic_vector(13 downto 0);
    
    ----------------------------------------------------------
    -- signal counter  : std_logic_vector(7 downto 0);
    signal counter  : std_logic_vector(15  downto 0);
    
    signal gpio_uctrl_r1, gpio_uctrl_r2: std_logic;
    signal wait_uctrl: std_logic;
    signal reset_r : std_logic;
    ----------------------------------------------------------
    type state_type is (FSM_IDLE, FSM_WRITING, FSM_WAITING); 
    signal next_state, state : state_type;
    
    component RAM_2_DEPTH
    port 
    (
        clka  : in std_logic;
        rsta  : in std_logic;
        ena   : in std_logic;
        wea   : in std_logic_vector(7 downto 0);
        addra : in std_logic_vector(8 downto 0);
        dina  : in std_logic_vector(63 downto 0);
        douta : out std_logic_vector(63 downto 0);
        clkb  : in std_logic;
        rstb  : in std_logic;
        enb   : in std_logic;
        web   : in std_logic_vector(7 downto 0);
        addrb : in std_logic_vector(8 downto 0);
        dinb  : in std_logic_vector(63 downto 0);
        doutb : out std_logic_vector(63 downto 0);
        rsta_busy : out std_logic;
        rstb_busy : out std_logic
    );
    end component;

begin

    RAM_2_DEPTH_inst : RAM_2_DEPTH
    PORT MAP 
    (
        clka  => BRAM_CLK_A,
        rsta  => BRAM_RST_A,
        ena   => BRAM_EN_A, 
        wea   => BRAM_WE_A, 
        addra => BRAM_ADDR_A(10 downto 2),
        dina  => BRAM_WRDATA_A,
        douta => BRAM_RDDATA_A,
        clkb  => CLK,
        rstb  => reset,
        enb   => enb,
        web   => web,  
        addrb => addr,
        dinb  => rdin,
        rsta_busy => open,
        rstb_busy => open
    );
    
    rdin <= din;
    addr <= x"00" & "0";
    
    -- Activacion de se�ales de control de la BRAM en funci�n del estado actual 
    process(state)
    begin
        case state is
            when FSM_IDLE =>
                enb <= '0';
                web <= x"00";
                leds8 <= gpi_ublaze & "0000000";
            when FSM_WRITING =>
                enb <= '1';
                web <= x"FF";
                leds8 <= gpi_ublaze & "1111111";
            when FSM_WAITING =>
                enb <= '0';
                web <= x"00";
                leds8 <= gpi_ublaze & "0001111";
            when others =>
                enb <= '0';
                web <= x"00";
                leds8 <= gpi_ublaze & "1110000";
        end case;
    end process;
    
    -- Registro para registrar cambio de nivel en se�al
    -- de control enviada por el micro hacia la FPGA:
    -- gpio_uctrl_r1: registra nivel bajo
    -- gpio_uctrl_r2: registra nivel alto
    process(clk)
    begin
        if clk'event and clk = '1' then
            gpio_uctrl_r1 <= gpi_ublaze;
            gpio_uctrl_r2 <= gpio_uctrl_r1;
            reset_r <= reset;
        end if;
    end process;
    
    -- Proceso para controlar activacion de se�al 
    -- wait_uctrl: esta se�al indica que el micro 
    -- ha activado el gpio del micro a la FPGA
    -- y la FPGA pasa del estado WAITING a WRITING
    process(gpio_uctrl_r1, gpio_uctrl_r2)
    begin
        if gpio_uctrl_r1 = '1' and gpio_uctrl_r2 = '0' then
            wait_uctrl <= '1';
        else
            wait_uctrl <= '0';
        end if;
    end process;
    
    -- Decodificaci�n de la m�quina de estados:
    -- IDLE: cuando se est� en el estado reset
    -- WAITING: cuando el micro gobierna. La transici�n
    -- de un estado WAITING a WRITING lo controla la se�al 
    -- wait_uctrl
    -- WRITING: cuando la FPGA est� escribiendo. El control
    -- de esta estado es mediante el contador. Si el contador alcanza
    -- la profundidad de la BRAM, se pasa al estado DONE. Se evita asi
    -- que una se�al entrante del micro pueda interrumpir la escritura en BRAM
    -- hasta que no se haya llenado completamente la BRAM.
    -- DONE: cuando la FPGA ha escrito toda la BRAM. La transici�n al 
    -- estado WAITING se produce cuando la FPGA activa la se�al gpio
    -- gpo_ublaze, indicando que el micro debe de tomar el control. 
    NEXT_STATE_DECODE : process(state, wait_uctrl, gpio_uctrl_r2)
    begin
        next_state <= state;
        case (state) is
            when FSM_IDLE =>
                if wait_uctrl = '0' then
                    next_state <= FSM_WRITING;
                end if;
            when FSM_WRITING => 
                if gpio_uctrl_r2 = '1' then
                    next_state <= FSM_WAITING;
                -- else
                    -- next_state <= FSM_WAITING;
                end if;
            when FSM_WAITING => 
                if gpio_uctrl_r2 = '0' then
                    next_state <=  FSM_WRITING;
                -- else
                    -- next_state <=  FSM_WAITING;
                end if;
            when others =>
                next_state <= FSM_IDLE;
        end case;
    end process;
    
    process(clk)
    begin
        if clk'event and clk = '1' then
            -- Estado IDLE durante reset
            if reset_r = '1' then
                state <= FSM_IDLE;
            else
                -- Actualizacion de estado registrado
                state <= next_state;
            end if;
        end if;
    end process;

end Behavioral;
