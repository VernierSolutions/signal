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
        -- AXI BRAM Single port controller, latency 1, 32b width, 1024 depth
        BRAM_CLK_A    : in  std_logic;
        BRAM_RST_A    : in  std_logic;
        BRAM_EN_A     : in  std_logic;
        BRAM_WE_A     : in  std_logic_vector(3  downto 0);
        BRAM_ADDR_A   : in  std_logic_vector(11  downto 0);
        BRAM_WRDATA_A : in  std_logic_vector(31 downto 0);
        BRAM_RDDATA_A : out std_logic_vector(31 downto 0);
        HOST_2_PL     : in std_logic;
        
        -- Senyales del BPF
        RESET         : in  std_logic;
        CLK           : in  std_logic;
        ND            : in  std_logic;
        DIN_IQ        : in  std_logic_vector(47 downto 0);
        FIR_ENA       : out std_logic;
        RDY           : out std_logic;
        DOUT_IQ       : out std_logic_vector(47 downto 0)
    );
    END COMPONENT;

--    COMPONENT mem_coeffs
--    PORT 
--    (
--        clka  : IN STD_LOGIC;
--        wea   : IN STD_LOGIC_VECTOR(0 DOWNTO 0);
--        addra : IN STD_LOGIC_VECTOR(8 DOWNTO 0);
--        dina  : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
--        clkb  : IN STD_LOGIC;
--        addrb : IN STD_LOGIC_VECTOR(8 DOWNTO 0);
--        doutb : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
--    );
--    END COMPONENT;

    COMPONENT bpf
    PORT 
    (
        aclk                            : IN STD_LOGIC;
        s_axis_data_tvalid              : IN STD_LOGIC;
        s_axis_data_tready              : OUT STD_LOGIC;
        s_axis_data_tdata               : IN STD_LOGIC_VECTOR(47 DOWNTO 0);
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
    
    COMPONENT mem_coeffs
    PORT 
    (
        clka      : IN  STD_LOGIC;
        rsta      : IN std_logic;
        ena       : IN  STD_LOGIC;
        wea       : IN  STD_LOGIC_VECTOR(3 DOWNTO 0);
        addra     : IN  STD_LOGIC_VECTOR(9 DOWNTO 0);
        dina      : IN  STD_LOGIC_VECTOR(31 DOWNTO 0);
        douta     : OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
        clkb      : IN  STD_LOGIC;
        rstb      : IN  STD_LOGIC;
        enb       : IN  STD_LOGIC;
        web       : IN  STD_LOGIC_VECTOR(3 DOWNTO 0);
        addrb     : IN  STD_LOGIC_VECTOR(9 DOWNTO 0);
        dinb      : IN  STD_LOGIC_VECTOR(31 DOWNTO 0);
        doutb     : OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
        rsta_busy : OUT STD_LOGIC;
        rstb_busy : OUT STD_LOGIC
    );
    END COMPONENT;

end package Hw_ComplexFir;