----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 22.12.2022 10:24:09
-- Design Name: 
-- Module Name: Pow_stimator - Behavioral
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

entity Pow_stimator is
    Port 
    ( 
        clk    : in std_logic;
        rst    : in std_logic;
        beta0  : in std_logic_vector(31 downto 0);
        beta1  : in std_logic_vector(31 downto 0); 
        nd     : in std_logic;
        IQ     : in std_logic_vector(63 downto 0);
        nd_out : out std_logic;
        Pn     : out std_logic_vector(31 downto 0)
    );
end Pow_stimator;

architecture Behavioral of Pow_stimator is

    signal I_fixed, Q_fixed : std_logic_vector(31 downto 0);
    SIGNAL I_fixed_valid, Q_fixed_valid    : std_logic;
    signal I_float, Q_float : std_logic_vector(31 downto 0);
    signal Fixed_2_Float_I_valid, Fixed_2_Float_Q_valid : std_logic;
    
    signal I_pow, Q_pow : std_logic_vector(31 downto 0);
    signal I_pow_valid, Q_pow_valid : std_logic;
    
    signal IQ_sum_res    : std_logic_vector(31 downto 0);
    signal IQ_sum_valid  : std_logic;
    
    signal mod_mult_beta_1_res    : std_logic_vector(31 downto 0);
    signal mod_mult_beta_1_valid  : std_logic;
    
    signal pn_prev_mult_beta_res   : std_logic_vector(31 downto 0);
    signal pn_prev_mult_beta_valid : std_logic;
    signal Pn_previous : std_logic_vector(31 downto 0);
    
    signal Pn_actual_res   : std_logic_vector(31 downto 0);
    signal Pn_actual_prev  : std_logic_vector(31 downto 0);
    signal Pn_actual_valid : std_logic;
    
begin

    -- Conversión de I en coma fija a flotante
    Fixed_2_Float_I : Fixed_2_Float
    port map
    (
        aclk                 => clk,
        s_axis_a_tvalid      => I_fixed_valid,
        s_axis_a_tdata       => I_fixed,
        m_axis_result_tvalid => Fixed_2_Float_I_valid,
        m_axis_result_tdata  => I_float
    );
    
    -- Conversión de Q en coma fija a flotante
    Fixed_2_Float_Q : Fixed_2_Float
    port map
    (
        aclk                 => clk,
        s_axis_a_tvalid      => Q_fixed_valid,
        s_axis_a_tdata       => Q_fixed,
        m_axis_result_tvalid => Fixed_2_Float_Q_valid,
        m_axis_result_tdata  => Q_float
    );
    
    -- I ** 2
    I_pow_inst : Pow
    PORT MAP 
    (
        aclk                 => clk,
        s_axis_a_tvalid      => Fixed_2_Float_I_valid,
        s_axis_a_tdata       => I_float,
        s_axis_b_tvalid      => Fixed_2_Float_I_valid,
        s_axis_b_tdata       => I_float,
        m_axis_result_tvalid => I_pow_valid,
        m_axis_result_tdata  => I_pow
    );
    
    -- Q ** 2
    Q_pow_inst : Pow
    PORT MAP 
    (
        aclk                 => clk,
        s_axis_a_tvalid      => Fixed_2_Float_Q_valid,
        s_axis_a_tdata       => Q_float,
        s_axis_b_tvalid      => Fixed_2_Float_Q_valid,
        s_axis_b_tdata       => Q_float,
        m_axis_result_tvalid => Q_pow_valid,
        m_axis_result_tdata  => Q_pow
    );
    
    -- (I ** 2) + (Q ** 2)
    -- IQ_sum_ready <= I_pow_ready and Q_pow_ready;
    IQ_sum_inst : IQ_sum
    PORT MAP 
    (
        aclk                 => clk,
        s_axis_a_tvalid      => I_pow_valid,
        s_axis_a_tdata       => I_pow,
        s_axis_b_tvalid      => Q_pow_valid,
        s_axis_b_tdata       => Q_pow,
        m_axis_result_tvalid => IQ_sum_valid,
        m_axis_result_tdata  => IQ_sum_res
    );
    
    -- ((I ** 2) + (Q ** 2)) * (Beta - 1)
    Mod_mult_beta_1 : Pow
    PORT MAP 
    (
        aclk                 => clk,
        s_axis_a_tvalid      => IQ_sum_valid,
        s_axis_a_tdata       => IQ_sum_res,
        s_axis_b_tvalid      => IQ_sum_valid,
        s_axis_b_tdata       => beta1,
        m_axis_result_tvalid => mod_mult_beta_1_valid,
        m_axis_result_tdata  => mod_mult_beta_1_res
    );
    
    -- Pn(n-1) * Beta
    pn_previous_mult : Pow
    PORT MAP 
    (
        aclk                 => clk,
        s_axis_a_tvalid      => pn_actual_valid,
        s_axis_a_tdata       => pn_previous,
        s_axis_b_tvalid      => pn_actual_valid,
        s_axis_b_tdata       => beta0,
        m_axis_result_tvalid => pn_prev_mult_beta_valid,
        m_axis_result_tdata  => pn_prev_mult_beta_res
    );
    
    -- Pn(n-1) * Beta +  ((I ** 2) + (Q ** 2)) * (Beta - 1)
    pn_actual : IQ_sum
    PORT MAP 
    (
        aclk                 => clk,
        s_axis_a_tvalid      => mod_mult_beta_1_valid,
        s_axis_a_tdata       => pn_prev_mult_beta_res,
        s_axis_b_tvalid      => mod_mult_beta_1_valid,
        s_axis_b_tdata       => mod_mult_beta_1_res,
        m_axis_result_tvalid => pn_actual_valid,
        m_axis_result_tdata  => pn_actual_res
    );

    -- Se registra la entrada del par IQ y se descompone en I y Q
    process(clk)
    begin
        if clk'event and clk = '1' then
            if rst = '1' then
                I_fixed <= (others => '0');
                Q_fixed <= (others => '0');
                I_fixed_valid <= '0';
                Q_fixed_valid <= '0';
                Pn <= (others => '0');
            else
                I_fixed <= IQ(63 downto 32);
                Q_fixed <= IQ(31 downto 0);
                I_fixed_valid <= '1';
                Q_fixed_valid <= '1';
                Pn <= Pn_previous;
            end if;
        end if;
    end process;
    
    -- Se registra la salida actual como P(n-1)
    process(clk)
    begin
        if clk'event and clk = '1' then
            nd_out <= nd;
            if rst = '1' then
                pn_previous <= (others => '0');
            else
                if nd = '1' then
                    if pn_actual_valid = '1' then
                        pn_previous <= pn_actual_res;
                    else
                        pn_previous <= (others => '0');
                    end if;
                end if;
            end if;
        end if;
    end process;
  
end Behavioral;
