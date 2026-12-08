----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date:    17:18:18 11/30/2015 
-- Design Name: 
-- Module Name:    ShiftRegister - Behavioral 
-- Project Name: 
-- Target Devices: 
-- Tool versions: 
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
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx primitives in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity ShiftRegisterLut is
generic 
(
    DATA_WIDTH: integer := 16;
    DEPTH: integer := 6
);
port 
(
    CLK: in std_logic;
    ENABLE : in std_logic;
    INPUT: in std_logic_vector(DATA_WIDTH-1 downto 0);
    OUTPUT: out std_logic_vector(DATA_WIDTH-1 downto 0)
);
end ShiftRegisterLut;

architecture Behavioral of ShiftRegisterLut is
    
    type SRLUT_TYPE is array(0 to DEPTH-1) of std_logic_vector(DATA_WIDTH-1 downto 0);
    signal shiftReg: SRLUT_TYPE;

begin

    shiftReg(0) <= INPUT;
    
    process (CLK)
    begin
        if (CLK = '1' and CLK'event) then
            if ENABLE = '1' then
                shiftReg(1 to DEPTH-1) <= shiftReg(0 to DEPTH -2); 
                OUTPUT <= shiftReg(DEPTH-1);
            end if;
        end if;
    end process;

end Behavioral;

