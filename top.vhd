library ieee;
use ieee.std_logic_1164.all;

entity top is
    port (
        clk_50   : in  std_logic;
        pb_pause : in  std_logic;
        pb_reset : in  std_logic;
        disp     : out std_logic_vector(39 downto 0)
    );
end entity;

architecture estrutura of top is

    component div_clk is
        port (
            clk_in  : in  std_logic;
            clk_out : out std_logic
        );
    end component;
    
    component mem1_256x8 is
        port (
            address : in  std_logic_vector(7 downto 0);
            clock   : in  std_logic;
            q       : out std_logic_vector(7 downto 0)
        );
    end component;

    component rom2_256x8 is
        port (
            address : in  std_logic_vector(7 downto 0);
            clock   : in  std_logic;
            q       : out std_logic_vector(7 downto 0)
        );
    end component;
    
    component piso is
        port (
            clk  : in  std_logic;
            load : in  std_logic;
            en   : in  std_logic;
            d    : in  std_logic_vector(7 downto 0);
            q    : out std_logic
        );
    end component;

    component det_seq is
        port (
            clk       : in  std_logic;
            I         : in  std_logic;
            en        : in  std_logic;
            reset_n   : in  std_logic;
            state_out : out std_logic_vector(2 downto 0);
            S         : out std_logic
        );
    end component;

    component counter is
        generic (LARGURA : integer := 9);
        port(
            clk     : in  std_logic;
            reset_n : in  std_logic;
            en      : in  std_logic;
            q       : out std_logic_vector(LARGURA - 1 downto 0)
        );
    end component;

    component dec7seg  is
        port(
            S      : in std_logic_vector (3 downto 0);
            HEX    : out std_logic_vector (6 downto 0)
        );
    end component;

    signal clk_lento, found, load_piso, 
    reset_det, pausado          : std_logic;
    signal piso_q, en_det, 
    en_run, en_addr             : std_logic;
    signal volta, ta, tb, tc    : std_logic := '0';
    signal estado               : std_logic_vector(2 downto 0);
    signal fase, estado4        : std_logic_vector(3 downto 0);
    signal addr                 : std_logic_vector(8 downto 0);
    signal data                 : std_logic_vector(7 downto 0);
    signal data1, data2         : std_logic_vector(7 downto 0);
begin
    load_piso   <= '1' when fase = "0010" else '0';
    en_run      <= not pausado;
    en_det      <= en_run when (fase >= "0011" and fase <="1010") else '0';
    en_addr     <= en_run when fase = "1111" else '0';
    data        <= data1 when addr(8) = '0' else (others => 'Z');
    data        <= data2 when addr(8) = '1' else (others => 'Z');
    reset_det   <= pb_reset and (not load_piso);
    u_div : div_clk
        port map (
            clk_in  => clk_50,
            clk_out => clk_lento
        );

    u_rom1 : mem1_256x8
        port map (
            address => addr(7 downto 0),
            clock   => clk_lento,
            q       => data1
        );

    u_rom2 : rom2_256x8
        port map (
            address => addr(7 downto 0),
            clock   => clk_lento,
            q       => data2
        );
    u_piso: piso
        port map (
            clk  => clk_lento,
            load => load_piso,
            en   => en_run,
            d    => data,
            q    => piso_q
        );

    u_det : det_seq
        port map (
            clk       => clk_lento,
            I         => piso_q,
            en        => en_det,
            reset_n   => reset_det,
            state_out => estado,
            S         => found
        );

    u_fase : counter
        generic map (LARGURA => 4)
        port map(
            clk     => clk_lento,
            reset_n => pb_reset,
            en      => en_run,
            q       => fase
        );


    u_addr : counter
        generic map (LARGURA => 9)
        port map(
            clk     => clk_lento,
            reset_n => pb_reset,
            en      => en_addr,
            q       => addr
        );

    process (pb_pause)
    begin
        if falling_edge(pb_pause) then
            ta <= not ta;
        end if;
    end process;

    process (found)
    begin
        if rising_edge(found) then
            tb <= not tb;
        end if;
    end process;

    process (clk_lento)
    begin
        if rising_edge(clk_lento) then
            if pb_reset = '0' then
                volta <= '0';
            elsif en_addr = '1' and addr = "111111111" then
                volta <= '1';
            else
                volta <= '0';
            end if;
        end if;
    end process;

    process (volta)
    begin
        if rising_edge(volta) then
            tc <= not tc;
        end if;
    end process;

    pausado <= ta xor tb xor tc;
    u_d1 : dec7seg
        port map (S => addr(3 downto 0), HEX => disp(6 downto 0));
    disp(7) <= '1';

    u_d2 : dec7seg
        port map (S => addr(7 downto 4), HEX => disp(14 downto 8));
    disp(15) <= not addr(8);

    u_d3 : dec7seg
        port map (S => data(3 downto 0), HEX => disp(22 downto 16));
    disp(23) <= '1';

    u_d4 : dec7seg
        port map (S => data(7 downto 4), HEX => disp(30 downto 24));
    disp(31) <= '1';

    estado4 <= '0' & estado;
    u_d5 : dec7seg
        port map (S => estado4, HEX => disp(38 downto 32));
    disp(39) <= '1';

end architecture;
