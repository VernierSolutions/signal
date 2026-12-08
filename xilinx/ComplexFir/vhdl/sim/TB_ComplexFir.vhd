----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 28.08.2023 08:47:11
-- Design Name: 
-- Module Name: TB_dyn_fir - Behavioral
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
use teltronic.TB_Coeffs.all;

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;
use ieee.std_logic_textio.all;
use std.textio.all;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity TB_ComplexFir is
--  Port ( );
end TB_ComplexFir;

architecture Behavioral of TB_ComplexFir is
    
    constant N_coeffs : integer := 201;
    -- constant addr_bits : integer :=  integer(ceil(log2(real(N_coeffs))));
    
    constant rst_cycles : integer := 3;
    
    constant data_I_file : string  := "FBK_I_0";
    constant data_Q_file : string  := "FBK_Q_0";

    constant CLK_freq : real := 230.4e6;
    constant CLK_period : time := 1000 ms / CLK_freq;
    
    signal CLK, RESET : std_logic;
    signal cnt_ND : integer;
    
    signal ND_tap, ND : std_logic;
    signal I_in, Q_in : std_logic_vector(23 downto 0);
    signal DIN_IQ : std_logic_vector(47 downto 0);
    
    signal RDY : std_logic;
    signal DOUT_IQ : std_logic_vector(47 downto 0);
    
    signal WEA : std_logic_vector(0 downto 0);
    signal ADDRA, addra_tap : std_logic_vector(7 downto 0);
    
    signal idx : integer := 0;
    
    signal TB_coeffs, tb_coeffs_tap : std_logic_vector(31 downto 0);
    signal coeff_real, coeff_imag : std_logic_vector(15 downto 0);
    
begin

    DUT_ComplexFir : ComplexFir
    generic map
    (
        N_coeffs => N_coeffs
    )
    port map 
    ( 
        WEA_HOST   => WEA      ,
        ADDRA_HOST => ADDRA    ,
        COEFF_IN   => TB_coeffs,
        RESET      => RESET    ,
        CLK        => CLK      ,
        ND         => ND       ,
        DIN_IQ     => DIN_IQ   ,
        RDY        => RDY      ,
        DOUT_IQ    => DOUT_IQ
    );
    

    RESET  <= '1', '0' after CLK_period * rst_cycles;
    -- WEA(0) <= '0', '1' after CLK_period  * ((N_coeffs - 1) + 3);
    -- WEA(0) <= '0', '1' after CLK_period  * ((N_coeffs - 1) + 3);
        
    process
    begin
        WEA(0) <= '0';
        wait for CLK_period * rst_cycles;
        WEA(0) <= '1';
        wait for CLK_period * N_coeffs;
        WEA(0) <= '0';
        wait;     
    end process;
        
    process
    begin
        CLK <= '1';
        wait for CLK_period / 2;
        CLK <= '0';
        wait for CLK_period / 2;
    end process;
    
    process(CLK)
    begin
        if CLK'event and CLK = '1' then
            ND <= ND_tap;
            if RESET = '1' then
                cnt_ND <= 0;
                ND_tap <= '0';
            else
                if cnt_ND < 31 then
                    cnt_ND <= cnt_ND + 1;
                    ND_tap <= '0';
                else
                    cnt_ND <= 0;
                    ND_tap <= '1';
                end if;
            end if;
        end if;
    end process;
    
    coeff_real <= TB_coeffs(31 downto 16);
    coeff_imag <= TB_coeffs(15 downto 0);
    process(CLK)
    begin
        if CLK'event and CLK = '1' then
            TB_coeffs <= coeffs_ri(idx);        
            ADDRA <= addra_tap;
            if RESET = '1' then
                addra_tap <= (others => '0');
                idx <= 0;
            else
                if (WEA(0) = '1') then
                    addra_tap <= std_logic_vector(unsigned(addra_tap) + 1);
                    idx <= idx + 1;
                end if;
            end if;
        end if;
    end process;
    
    DIN_IQ <= I_in & Q_in;
    
    -- Lectura de muestras de entrada I
    data_read_I: process(CLK)
        file TextFile : text open READ_MODE is data_I_file;
        variable TextIn : integer;
        variable Linelength : line;
    begin
        if (CLK = '1' and CLK'event) then
            if (not endfile(TextFile)) then
                if ND_tap = '1' then
                    readline (TextFile, LineLength);    -- read a line
                    read (LineLength, TextIn);          -- Put the line in a workable variable
                    I_in   <= std_logic_vector(to_signed(TextIn, 16)) & x"00";
                end if;
            end if;
        end if;
    end process; 

     -- Lectura de muestras de entrada Q
    data_read_Q: process(CLK)
        file TextFile : text open READ_MODE is data_Q_file;
        variable TextIn : integer;
        variable Linelength : line;
    begin
        if (CLK = '1' and CLK'event) then
            if (not endfile(TextFile)) then
                if ND_tap = '1' then
                    readline (TextFile, LineLength);    -- read a line
                    read (LineLength, TextIn);          -- Put the line in a workable variable
                    Q_in   <= std_logic_vector(to_signed(TextIn, 16)) & x"00";
                end if;
            end if;
        end if;
    end process; 
    
    process(CLK)
        -- Variables para la escritura del fichero de resultados a comparar con Matlab
        file write_file_I : text open write_mode is "results_I.dat";
        variable data_write_line_I : line;
        Variable data_write_I : integer;
        
        file write_file_Q : text open write_mode is "results_Q.dat";
        variable data_write_line_Q : line;
        Variable data_write_Q : integer;
    begin
        if CLK'event and CLK = '1' then
            if RDY = '1' then
                -- Se guarda I
                data_write_I := to_integer(signed(DOUT_IQ(47 downto 24)));
                write(data_write_line_I, data_write_I);
                writeline(write_file_I, data_write_line_I);
                
                -- Se guarda Q
                data_write_Q := to_integer(signed(DOUT_IQ(23 downto 0)));
                write(data_write_line_Q, data_write_Q);
                writeline(write_file_Q, data_write_line_Q);
            end if;
        end if;
    end process;
  

end Behavioral;
