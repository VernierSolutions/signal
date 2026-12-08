----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 07.12.2022 10:40:23
-- Design Name: 
-- Module Name: TB_data_path - Behavioral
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
use std.textio.all;
use IEEE.NUMERIC_STD.ALL;
USE ieee.math_real.round;
library work;
use work.Hw.all;

entity TB_ACP is
end TB_ACP;

use work.Help.all;

architecture Behavioral of TB_ACP is

    constant Inputs       : integer := 2;
    constant bits_input   : integer := 23;
    constant samples_file : string  := "samples.dat";

    constant CLK_FPGA_freq : real := 345.6e6; -- 216 MHz
    constant CLK_DEC_freq  : real := 144.0e3;  -- 36  MHz
    
    constant CLK_FPGA_period : time := 1000ms / CLK_FPGA_freq;
    constant CLK_DEC_period  : time := 1000ms / CLK_DEC_freq;
    
    constant cycles : integer := integer(real(CLK_FPGA_freq) / real(CLK_DEC_freq));
    
    type rvector is array(integer range <>) of integer;
    
    
    signal rst : std_logic;
    signal CLK_FPGA : std_logic;
    signal CLK_DEC : std_logic;

    signal I_samples  : std_logic_vector(31 downto 0);
    signal Q_samples  : std_logic_vector(31 downto 0);
    signal IQ_samples : std_logic_vector(63 downto 0);
    
    constant beta0_real : real := 0.99;
    signal beta0 : std_logic_vector(31 downto 0) := float_2_slv(beta0_real);
    
    constant beta1_real : real := 1.0 - beta0_real;
    signal beta1 : std_logic_vector(31 downto 0) := float_2_slv(beta1_real);
    
    signal cnt : integer;
    signal nd : std_logic;
    
    signal nd_acp : std_logic;
    signal Pn_noMixed, Pn_Mixed : std_logic_vector(31 downto 0);
    
begin
   
    UUT_ACP_measure : ACP_measure
    port map
    ( 
        clk   => clk_fpga ,
        rst   => rst  ,
        nd    => nd   ,
        IQ    => IQ_samples,
        beta0 => beta0,
        beta1 => beta1,
        nd_out => nd_acp, 
        Pn_noMixed => Pn_noMixed,
        Pn_Mixed   => Pn_Mixed
    );
   
    rst <= '1', '0' after CLK_FPGA_period * 32; 

    -- Es importante definir as� el reloj para evitar estados indefinidos cuando se 
    -- inicia la simulaci�n!!! Si no, da un error debido a que el puerto de entrada 
    -- s_axis_data_tvalid del primer FIR tiene como entrada un estado esp�reo (U). 
    -- https://forums.xilinx.com/t5/Simulation-and-Verification/vivado-2015-1-simulation-error-Failure-ERROR-add-1-must-be-in/td-p/600653
    PROCESS
    BEGIN
        CLK_FPGA <= '1';
        wait for CLK_FPGA_period / 2;
        CLK_FPGA <= '0';
        wait for CLK_FPGA_period / 2;
    END PROCESS;

    -- Process to read the data from the "samples.dat" FILE
    -- The data is loaded into the array data_buffer.
    IQ_samples <= I_samples & Q_samples; 
    data_read_samples: process(CLK_FPGA)
        file TextFile : text open READ_MODE is samples_file;
        variable TextIn : integer;
        variable Linelength : line;
        variable SamplesData : std_logic_vector(15 downto 0);
        variable data_read : rvector(0 to Inputs - 1);
    begin
        I_samples <= std_logic_vector(to_signed(data_read(0), bits_input)) & x"00" & '0';
        Q_samples <= std_logic_vector(to_signed(data_read(1), bits_input)) & x"00" & '0';
        if CLK_FPGA = '1' and CLK_FPGA'event then
            if rst = '1' then
                for ii in 0 to Inputs - 1 loop
                    data_read(ii) := 0;
                end loop;        
            else
                if nd = '1' then
                    readline (TextFile, LineLength);    -- read a line
                    for ii in 0 to Inputs - 1 loop
                        read(LineLength, data_read(ii));
                    end loop;
                end if;
            end if;
        end if;
    end process;
    
    process(clk_fpga)
    begin
        if clk_fpga'event and clk_fpga = '1' then
            if rst = '1' then
                cnt <= 0;
                nd <= '0';
            else
                if cnt = cycles then
                    cnt <= 0;
                    nd <= '1';
                else
                    cnt <= cnt + 1;
                    nd <= '0';   
                end if;
            end if;
        end if;
    end process;


end Behavioral;
