library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity galois_cell is
Port 
( 
	s : in  std_logic;
	a : in  std_logic;
	b : in  std_logic;
	c : out std_logic
);
end galois_cell;

architecture Behavioral of galois_cell is
	
begin
	
	c <= (a xor b) when s = '1' else a;
  
end Behavioral;