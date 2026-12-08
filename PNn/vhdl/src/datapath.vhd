library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity datapath is
    generic (WIDTH : integer := 32);
    port (
        clk      : in  std_logic;
        reset    : in  std_logic;
        load     : in  std_logic;
		nd_in    : in  std_logic;
        seed     : in  std_logic_vector(WIDTH-1 downto 0);
        s_config : in  std_logic_vector(WIDTH-1 downto 0);
        nd_out   : out std_logic;
        data_out : out std_logic_vector(WIDTH-1 downto 0);
        finish   : out std_logic
    );
end datapath;

architecture Structural of datapath is

    component galois_cell
        port (
            s : in  std_logic;
            a : in  std_logic;
            b : in  std_logic;
            c : out std_logic
        );
    end component;

    signal state      : std_logic_vector(WIDTH-1 downto 0);
    signal next_state : std_logic_vector(WIDTH-1 downto 0);
    signal s          : std_logic_vector(WIDTH-1 downto 0);
    signal load_tap   : std_logic;

begin

   
    gen_galois_cells: for i in WIDTH-1 downto 0 generate
        -- Caso para celdas donde i < WIDTH-1 (tienen una celda a la izquierda)
        middle_cells: if i < WIDTH-1 generate
            cell_inst: galois_cell
                port map 
                (
                    s => s_config(i),
                    a => state(i+1), -- Recibe el estado de la izquierda
                    b => state(0),
                    c => next_state(i)
                );
        end generate middle_cells;

        -- Caso para la celda más significativa (i = WIDTH-1)
        -- Aquí es donde conectas la "entrada" si no es un bucle cerrado total
        last_cell: if i = WIDTH-1 generate
            cell_inst: galois_cell
                port map 
                (
                    s => s_config(i),
                    a => state(0),        -- O el bit de entrada que corresponda
                    b => '0',
                    c => next_state(i)
                );
        end generate last_cell;
        end generate gen_galois_cells;
                
    process(clk, reset)
    begin
        if reset = '1' then
            state <= (others => '0');
        elsif rising_edge(clk) then
            if load = '1' then
                state <= seed;
            elsif nd_in = '1' then
                state <= next_state;
            end if;
        end if;
    end process;

    data_out <= state;
    process(clk, reset)
    begin
        if rising_edge(clk) then
            load_tap <= load;
            nd_out <= nd_in;
        end if;
    end process;
    
    finish <= ('1' and not load_tap) when state = seed else '0';            
    
end Structural;