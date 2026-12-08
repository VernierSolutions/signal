----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.12.2022 13:56:36
-- Design Name: 
-- Module Name: Fir_Filter - Behavioral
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

library work;
use work.Hw.all;

entity Fir_Filter is
    Port 
    ( 
        clk          : in std_logic;
        nd           : in std_logic;
        I            : in std_logic_vector(23 downto 0);      
        Q            : in std_logic_vector(23 downto 0);
        nd_out       : out std_logic;
        IQ           : out std_logic_vector(63 downto 0)
    );
end Fir_Filter;

architecture Behavioral of Fir_Filter is

    signal I_fir_valid, Q_fir_valid : std_logic;
    signal I_fir, Q_fir : std_logic_vector(63 downto 0);

begin
    
    nd_out <= I_fir_valid and Q_fir_valid;
    IQ <= I_fir(61 downto 30) & Q_fir(61 downto 30);
    
    -- Filtro para se�al I sin mezclar
    Fir_12p5K_I : Fir_12p5K
    port map
    (
        aclk               => clk,
        s_axis_data_tvalid => nd,
        s_axis_data_tready => open,
        s_axis_data_tdata  => I,
        m_axis_data_tvalid => I_fir_valid,
        m_axis_data_tdata  => I_fir
    );
    
    -- Filtro para se�al Q sin mezclar
    Fir_12p5K_Q : Fir_12p5K
    port map
    (
        aclk               => clk,
        s_axis_data_tvalid => nd,
        s_axis_data_tready => open,
        s_axis_data_tdata  => Q,
        m_axis_data_tvalid => Q_fir_valid,
        m_axis_data_tdata  => Q_fir
    );

end Behavioral;
