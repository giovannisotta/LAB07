library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity piso is
    port (
        clk  : in  std_logic;
        load : in  std_logic;
        en   : in  std_logic;
        d    : in  std_logic_vector(7 downto 0);
        q    : out std_logic
    );
end entity;

architecture comportamento of piso is
    signal reg : std_logic_vector(7 downto 0) := (others => '0');
begin
    process (clk)
    begin
        if(rising_edge(clk) and en = '1') then
            if load = '1' then
                reg <= d;
            else
                reg <=reg(6 downto 0) & '0';
            end if;
        end if;
    end process;

    q <= reg(7);
end architecture;
