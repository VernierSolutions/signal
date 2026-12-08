
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;
use ieee.math_real.all;

package Help is

    type t_vector is array (natural range <>) of integer;
    type data_t   is array (natural range <>, natural range <>) of real;
    
    function float_2_slv 
    (
        num : real := 0.0
    )
    return std_logic_vector;
    
end package Help;

package body Help is
    ----------------------------------------------------------------------------------------------------
    function  float_2_slv 
    (
        num : real := 0.0
    ) 
    return std_logic_vector is
    
        constant bits_exponent : integer := 8;
        constant bits_mantissa : integer := 23;
        
        variable abs_num : real;
        variable sign : std_logic;
        variable exponent : real;
        variable exponent_norm : std_logic_vector(bits_exponent-1 downto 0);
        variable mantissa : real;
        variable mantissa_norm : std_logic_vector(bits_mantissa - 1 downto 0);
        variable quotient : real;
        
        variable slv  : std_logic_vector(31 downto 0);
        
    begin
        
        sign := '0';
        abs_num := abs(num);
        if num < 0.0 then
            sign := '1';
        end if;
        
        exponent := floor(log2(abs_num));
        quotient := 2.0 ** exponent;
        mantissa := abs_num / quotient;
        
        exponent_norm := std_logic_vector(to_unsigned(natural(127.0+exponent), bits_exponent));
        mantissa_norm := std_logic_vector(to_signed(natural(round(mantissa*(2.0**(bits_mantissa)))), bits_mantissa));
        
        slv := sign & exponent_norm & mantissa_norm;
        
        return slv;
    end;
    
-- or simply return in1 and in2;
end package body Help;