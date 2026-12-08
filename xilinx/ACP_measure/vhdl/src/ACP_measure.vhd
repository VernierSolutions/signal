----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 22.12.2022 10:21:06
-- Design Name: 
-- Module Name: ACP_measure - Behavioral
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

library work;
use work.Hw.all;

entity ACP_measure is
    Port 
    ( 
        clk   : in std_logic;
        rst   : in std_logic;
        nd    : in std_logic;
        IQ    : in std_logic_vector(63 downto 0);
        beta0 : in std_logic_vector(31 downto 0);
        beta1 : in std_logic_vector(31 downto 0);
        nd_out: out std_logic;
        Pn_noMixed : out std_logic_vector(31 downto 0);
        Pn_Mixed   : out std_logic_vector(31 downto 0)
    );
end ACP_measure;

architecture Behavioral of ACP_measure is

    signal nd_mixer, nd_noMixed_fir, nd_Mixed_fir : std_logic;
    signal I, Q : std_logic_vector(23 downto 0);
    signal I_mixed, Q_mixed : std_logic_vector(23 downto 0);
    
    signal nd_Pn_noMixed, nd_Pn_Mixed : std_logic; 
    signal IQ_filt_noMixed : std_logic_vector(63 downto 0);
    signal IQ_filt_Mixed   : std_logic_vector(63 downto 0);

begin

    nd_out <= nd_Pn_noMixed and nd_Pn_Mixed; 

    Mixer_inst : Mixer
    port map
    ( 
        clk     => clk    ,
        rst     => rst    ,
        nd      => nd     ,
        IQ      => IQ     ,
        nd_out  => nd_mixer ,
        I       => I      ,     
        I_mixed => I_mixed,
        Q       => Q      ,
        Q_mixed => Q_mixed
    );

    Fir_Filter_noMixed : Fir_Filter
    port map
    ( 
        clk    => clk   ,
        nd     => nd_mixer,
        I      => I     ,
        Q      => Q     ,
        nd_out => nd_noMixed_fir,
        IQ     => IQ_filt_noMixed
    );
    
    Fir_Filter_Mixed : Fir_Filter
    port map
    ( 
        clk     => clk   ,
        nd      => nd_mixer,
        I      => I_mixed,
        Q      => Q_mixed,
        nd_out => nd_mixed_fir,
        IQ     => IQ_filt_Mixed
    );
    
    -- Pn_noMixed <= x"01478566";
    Pow_stimator_noMixed : Pow_stimator
    port map
    ( 
        clk    => clk  ,
        rst    => rst  ,
        beta0  => beta0,
        beta1  => beta1, 
        nd     => nd_noMixed_fir,
        nd_out => nd_Pn_noMixed,
        IQ     => IQ_filt_noMixed,
        Pn     => Pn_noMixed   
    );
    
    -- Pn_Mixed <= x"F1045852";
    Pow_stimator_Mixed : Pow_stimator
    port map
    ( 
        clk    => clk  ,
        rst    => rst  ,
        beta0  => beta0,
        beta1  => beta1, 
        nd     => nd_Mixed_fir,
        nd_out => nd_Pn_Mixed,
        IQ     => IQ_filt_Mixed,
        Pn     => Pn_Mixed   
    );

end Behavioral;
