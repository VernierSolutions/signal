library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

package Hw is


    constant mixer_lat : integer := 5; 
    constant zeros : std_logic_vector(6 downto 0) := "0000000";

    component ACP_measure is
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
    end component;
    
    component Pow_stimator is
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
    end component;
    
    component Mixer is
    Port 
    ( 
        clk     : in std_logic;
        rst     : in std_logic;
        nd      : in std_logic;
        IQ      : in std_logic_vector(63 downto 0);
        nd_out  : out std_logic;
        I       : out std_logic_vector(23 downto 0);      
        I_mixed : out std_logic_vector(23 downto 0);
        Q       : out std_logic_vector(23 downto 0);
        Q_mixed : out std_logic_vector(23 downto 0)
    );
    end component;
    
    component Fir_Filter is
    Port 
    ( 
        clk          : in std_logic;
        nd           : in std_logic;
        I            : in std_logic_vector(23 downto 0);
        Q            : in std_logic_vector(23 downto 0);
        nd_out       : out std_logic;
        IQ           : out std_logic_vector(63 downto 0)
    );
    end component;
    
    component ShiftRegisterLut is
    generic 
    (
        DATA_WIDTH : integer := 16;
        DEPTH      : integer := 6
    );
    port 
    (
        CLK    : in std_logic;
        ENABLE : in std_logic;
        INPUT  : in std_logic_vector(DATA_WIDTH-1 downto 0);
        OUTPUT : out std_logic_vector(DATA_WIDTH-1 downto 0)
    );
    end component;
    
    COMPONENT Fixed_2_Float
    PORT 
    (
        aclk                 : IN STD_LOGIC;
        s_axis_a_tvalid      : IN STD_LOGIC;
        s_axis_a_tdata       : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
        m_axis_result_tvalid : OUT STD_LOGIC;
        m_axis_result_tdata  : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
    );
    END COMPONENT;

    COMPONENT Pow
    PORT 
    (
        aclk                 : IN STD_LOGIC;
        s_axis_a_tvalid      : IN STD_LOGIC;
        s_axis_a_tdata       : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
        s_axis_b_tvalid      : IN STD_LOGIC;
        s_axis_b_tdata       : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
        m_axis_result_tvalid : OUT STD_LOGIC;
        m_axis_result_tdata  : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
    );
    END COMPONENT;
    
    COMPONENT IQ_sum
    PORT 
    (
        aclk                 : IN STD_LOGIC;
        s_axis_a_tvalid      : IN STD_LOGIC;
        s_axis_a_tdata       : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
        s_axis_b_tvalid      : IN STD_LOGIC;
        s_axis_b_tdata       : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
        m_axis_result_tvalid : OUT STD_LOGIC;
        m_axis_result_tdata  : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
    );
    END COMPONENT;
    
    COMPONENT nco
    PORT 
    (
        aclk                 : IN STD_LOGIC;
        aclken               : IN STD_LOGIC;
        m_axis_data_tvalid   : OUT STD_LOGIC;
        m_axis_data_tdata    : OUT STD_LOGIC_VECTOR(47 DOWNTO 0)
    );
    END COMPONENT;
    
    COMPONENT Mixer_DSP
    PORT 
    (
        CLK : IN STD_LOGIC;
        A   : IN STD_LOGIC_VECTOR(24 DOWNTO 0);
        B   : IN STD_LOGIC_VECTOR(17 DOWNTO 0);
        P   : OUT STD_LOGIC_VECTOR(42 DOWNTO 0)
    );
    END COMPONENT;
    
    COMPONENT cmpy_0
    PORT 
    (
        aclk               : IN STD_LOGIC;
        s_axis_a_tvalid    : IN STD_LOGIC;
        s_axis_a_tdata     : IN STD_LOGIC_VECTOR(63 DOWNTO 0);
        s_axis_b_tvalid    : IN STD_LOGIC;
        s_axis_b_tdata     : IN STD_LOGIC_VECTOR(47 DOWNTO 0);
        m_axis_dout_tvalid : OUT STD_LOGIC;
        m_axis_dout_tdata  : OUT STD_LOGIC_VECTOR(95 DOWNTO 0)
    );
    END COMPONENT; 
   
    COMPONENT Fir_12p5K
    PORT 
    (
        aclk               : IN STD_LOGIC;
        s_axis_data_tvalid : IN STD_LOGIC;
        s_axis_data_tready : OUT STD_LOGIC;
        s_axis_data_tdata  : IN STD_LOGIC_VECTOR(23 DOWNTO 0);
        m_axis_data_tvalid : OUT STD_LOGIC;
        m_axis_data_tdata  : OUT STD_LOGIC_VECTOR(63 DOWNTO 0)
    );
    END COMPONENT;

end package Hw;