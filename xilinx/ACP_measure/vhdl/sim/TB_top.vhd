----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 18.08.2021 13:25:40
-- Design Name: 
-- Module Name: TB_ram - Behavioral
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

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity TB_top is
--  Port ( );
end TB_top;

architecture Behavioral of TB_top is

    signal ClkFreq  : real := 100.0e6;
    signal ClkPeriod: time := 1000ms / ClkFreq;

    signal clk_p: std_logic := '1';
    signal clk_n: std_logic;
    signal clk  : std_logic; 
    signal reset: std_logic;
    
    signal gpi_ublaze: std_logic;
    signal gpo_ublaze: std_logic;
    signal data_in : std_logic_vector(13 downto 0);
    signal new_data : std_logic;
    
    component ADC_DataCapturer is
    Port 
    ( 
        clk_p, clk_n : in  std_logic;
        reset        : in  std_logic;
         gpi_ublaze   : in  std_logic;
         gpo_ublaze   : out std_logic;
        -- rdbk_signal  : out std_logic;
        new_data : in std_logic;
        data_in  : in  std_logic_vector(13 downto 0)
        -- data_out     : out std_logic_vector(31 downto 0)
    );
    end component;

begin

    UUT_write_ram: ADC_DataCapturer 
    port map
    ( 
        clk_p => clk_p, 
        clk_n => clk_n,
        reset => reset,
         gpi_ublaze => gpi_ublaze,
         gpo_ublaze => gpo_ublaze,
        new_data => new_data,
        data_in => data_in
    );

    clk_p <= not clk_p after ClkPeriod;
    clk_n <= not clk_p;
    clk   <= clk_p; 
    reset <= '1', '0' after ClkPeriod * 20;

--    process(gpo_ublaze)
--    begin
--        if gpo_ublaze = '1' then
--            gpi_ublaze <= '0';
--        else
--            gpi_ublaze <= '1', '0' after ClkPeriod * 786;
--        end if;
--    end process;
    
    
    process
    begin
        gpi_ublaze <= '0';
        wait for ClkPeriod * 24;
        gpi_ublaze <= '1';
        wait for ClkPeriod * 12;
        gpi_ublaze <= '0';
        wait for ClkPeriod * 2;
        gpi_ublaze <= '1';
        wait for ClkPeriod * 2;
        gpi_ublaze <= '0';
        wait for ClkPeriod * 256;
        gpi_ublaze <= '1';
        wait for ClkPeriod * 2;
        gpi_ublaze <= '0';
        wait for ClkPeriod * 2;
        gpi_ublaze <= '1';
        wait for ClkPeriod * 420;
        gpi_ublaze <= '0';
        wait for ClkPeriod * 2;
        gpi_ublaze <= '1';
        wait for ClkPeriod * 2;
        gpi_ublaze <= '1';
        wait for ClkPeriod * 2;
        gpi_ublaze <= '0';
        wait for ClkPeriod * 256;
        gpi_ublaze <= '1';
        wait for ClkPeriod * 40;
        gpi_ublaze <= '0';
        wait for ClkPeriod * 256;
        gpi_ublaze <= '1';
        wait for ClkPeriod * 40;
        gpi_ublaze <= '0';
        wait for ClkPeriod * 256;
        gpi_ublaze <= '1';
        wait for ClkPeriod * 40;
        gpi_ublaze <= '0';
        wait for ClkPeriod * 256;
        gpi_ublaze <= '1';
        wait for ClkPeriod * 40;
        gpi_ublaze <= '0';
        wait for ClkPeriod * 256;
        gpi_ublaze <= '1';
        wait for ClkPeriod * 40;
        gpi_ublaze <= '0';
        wait;
    end process;
    
    process
    begin
        new_data <= '0';
        wait for ClkPeriod * 62;
        new_data <= '1';
        wait for ClkPeriod * 45;
        new_data <= '0';
        wait for ClkPeriod * 17;
        new_data <= '1';
        wait for ClkPeriod * 89;
        new_data <= '0';
        wait for ClkPeriod * 27;
        new_data <= '1';
        wait for ClkPeriod * 128;
        new_data <= '0';
        wait for ClkPeriod * 25;
        new_data <= '1';
        wait for ClkPeriod * 96;
        new_data <= '0';
        wait for ClkPeriod * 47;
        new_data <= '1';
        wait for ClkPeriod * 314;
        wait;
    end process;
    
    process(clk)
    begin
        if clk'event and clk = '1' then
            if reset = '1' then
                data_in <= (others => '0');
            else
                if new_data = '1' then
                    data_in <= std_logic_vector(unsigned(data_in) + 1);
                end if;
                -- if gpo_ublaze = '1' then
                    -- data_in <= std_logic_vector(unsigned(data_in) + 1);
                -- else
                    -- data_in <= (others => '0');
                -- end if;
            end if;
        end if;
    end process;
    
end Behavioral;
