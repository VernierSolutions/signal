library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.math_real.all;

package Hw_ComplexFir is 

    component ComplexFir is
    Generic 
    (
        N_coeffs : integer := 100
    );
    Port 
    ( 
        WEA_HOST   : IN STD_LOGIC_VECTOR(0 DOWNTO 0);
        ADDRA_HOST : IN STD_LOGIC_VECTOR(7 DOWNTO 0);
        COEFF_IN   : in std_logic_vector(31 downto 0);
        RESET      : in  std_logic;
        CLK        : in  std_logic;
        ND         : in  std_logic;
        DIN_IQ     : in  std_logic_vector(47 downto 0);
        RDY        : out std_logic;
        DOUT_IQ    : out std_logic_vector(47 downto 0)
    );
    end component;

    COMPONENT mem_coeffs
    PORT 
    (
        clka  : IN STD_LOGIC;
        ena   : IN STD_LOGIC;
        wea   : IN STD_LOGIC_VECTOR(0 DOWNTO 0);
        addra : IN STD_LOGIC_VECTOR(7 DOWNTO 0);
        dina  : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
        douta : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
    );
    END COMPONENT;

    COMPONENT fir_reload
    PORT 
    (
        aclk                            : IN STD_LOGIC;
        s_axis_data_tvalid              : IN STD_LOGIC;
        s_axis_data_tready              : OUT STD_LOGIC;
        s_axis_data_tdata               : IN STD_LOGIC_VECTOR(47 DOWNTO 0);
        -- s_axis_data_tlast               : IN STD_LOGIC;
        s_axis_config_tvalid            : IN STD_LOGIC;
        s_axis_config_tready            : OUT STD_LOGIC;
        s_axis_config_tdata             : IN STD_LOGIC_VECTOR(7 DOWNTO 0);
        s_axis_reload_tvalid            : IN STD_LOGIC;
        s_axis_reload_tready            : OUT STD_LOGIC;
        s_axis_reload_tlast             : IN STD_LOGIC;
        s_axis_reload_tdata             : IN STD_LOGIC_VECTOR(15 DOWNTO 0);
        m_axis_data_tvalid              : OUT STD_LOGIC;
        m_axis_data_tdata               : OUT STD_LOGIC_VECTOR(95 DOWNTO 0);
        event_s_reload_tlast_missing    : OUT STD_LOGIC;
        event_s_reload_tlast_unexpected : OUT STD_LOGIC
    );
    END COMPONENT;
    
    component ram_coeffs
    port 
    (
        clka  : in std_logic;
        rsta  : in std_logic;
        ena   : in std_logic;
        wea   : in std_logic_vector(3 downto 0);
        addra : in std_logic_vector(15 downto 0);
        dina  : in std_logic_vector(31 downto 0);
        douta : out std_logic_vector(31 downto 0);
        clkb  : in std_logic;
        rstb  : in std_logic;
        enb   : in std_logic;
        web   : in std_logic_vector(3 downto 0);
        addrb : in std_logic_vector(15 downto 0);
        dinb  : in std_logic_vector(31 downto 0);
        doutb : out std_logic_vector(31 downto 0);
        rsta_busy : out std_logic;
        rstb_busy : out std_logic
    );
    end component;

end package Hw_ComplexFir;