----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 25.12.2022 09:43:07
-- Design Name: 
-- Module Name: Mixer - Behavioral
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
use work.Help.all;

entity Mixer is
    Port 
    ( 
        clk    : in std_logic;
        rst    : in std_logic;
        nd     : in std_logic;
        IQ     : in std_logic_vector(63 downto 0);
        nd_out : out std_logic;
        I       : out std_logic_vector(23 downto 0);      
        I_mixed : out std_logic_vector(23 downto 0);
        Q       : out std_logic_vector(23 downto 0);
        Q_mixed : out std_logic_vector(23 downto 0)
    );
end Mixer;

architecture Behavioral of Mixer is

    signal I_fixed, Q_fixed : std_logic_vector(31 downto 0);
    signal IQ_fixed_mult    : std_logic_vector(63 downto 0); 
    signal I_reg, Q_reg : std_logic_vector(31 downto 0);

    signal nco_valid : std_logic;
    signal SinCos    : std_logic_vector(47 downto 0);
    signal SinCos_mult : std_logic_vector(47 downto 0);
    signal sin_reg, cos_reg : std_logic_vector(23 downto 0);
    
    signal I_mixed_DSP, Q_mixed_DSP : std_logic_vector(42 downto 0);
    
    signal cmpy_valid, cmpy_nd : std_logic;
    signal IQ_mixed : std_logic_vector(95 downto 0); 
    
    signal cnt : integer;
    signal aclken : std_logic;

begin

    nco_inst : nco
    port map
    (
        aclk                 => clk,
        aclken               => nd,
        m_axis_data_tvalid   => nco_valid,
        m_axis_data_tdata    => SinCos
    );
    
    
    IQ_fixed_mult <= Q_fixed & I_fixed;
    SinCos_mult   <= sin_reg & COS_reg;
    
    ComplexMultiplier : cmpy_0
    PORT MAP 
    (
        aclk               => CLK,
        s_axis_a_tvalid    => nco_valid,
        s_axis_a_tdata     => IQ_fixed_mult,
        s_axis_b_tvalid    => nco_valid,
        s_axis_b_tdata     => SinCos_mult,
        m_axis_dout_tvalid => cmpy_nd,
        m_axis_dout_tdata  => IQ_mixed
    );
    
--    Mixer_I : Mixer_DSP
--    port map
--    (
--        CLK => clk,
--        A   => I_fixed,
--        B   => cos_reg,
--        P   => I_mixed_DSP
--    );
    
--    Mixer_Q : Mixer_DSP
--    port map
--    (
--        CLK => clk,
--        A   => Q_fixed,
--        B   => sin_reg,
--        P   => Q_mixed_DSP
--    );
    
    I <= I_reg(24 downto 1);
    ShiftRegisterLut_I : ShiftRegisterLut
    generic map
    (
        DATA_WIDTH => 32,
        DEPTH      => mixer_lat
    )
    port map
    (
        CLK    => clk,
        ENABLE => '1',
        INPUT  => I_fixed,
        OUTPUT => I_reg
    );
    
    Q <= Q_reg(24 downto 1);
    ShiftRegisterLut_Q : ShiftRegisterLut
    generic map
    (
        DATA_WIDTH => 32,
        DEPTH      => mixer_lat
    )
    port map
    (
        CLK    => clk,
        ENABLE => '1',
        INPUT  => Q_fixed,
        OUTPUT => Q_reg
    );
    
    process(clk)
    begin
        if clk'event and clk = '1' then
            -- I_mixed <= I_mixed_DSP(41 downto 18);
            -- Q_mixed <= Q_mixed_DSP(41 downto 18);
            Q_mixed <= IQ_mixed(88 downto 65);
            I_mixed <= IQ_mixed(40 downto 17);
            if rst = '1' then
                I_fixed <= (others => '0');
                Q_fixed <= (others => '0');
                nd_out <= '0';
                sin_reg  <= (others => '0');
                cos_reg  <= (others => '0');
                cmpy_valid <= '0';
            else
                if nco_valid = '1' then
                    nd_out <= nd;
                    I_fixed <= x"0" & "000" & IQ(62 downto 38);
                    Q_fixed <= x"0" & "000" & IQ(30 downto 6);
                    cos_reg <= x"0" & "00" & SinCos(23 downto 6);
                    sin_reg <= x"0" & "00" & SinCos(47 downto 30);
                end if;
            end if;
        end if;
    end process;

end Behavioral;
