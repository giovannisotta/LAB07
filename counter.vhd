library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity counter is
    generic (
        LARGURA: integer := 9
    );
    port (
        clk       : in  std_logic;
        reset_n   : in  std_logic;
        en        : in  std_logic;
        q         : out std_logic_vector(LARGURA - 1 downto 0)  
  );
end entity;

architecture comportamento of counter is
  signal cont : unsigned(LARGURA - 1 downto 0) := (others => '0');
begin
  process(clk)
  begin
    if(rising_edge(clk)) then
      if(reset_n = '0') then
        cont <= (others => '0');
      elsif en = '1' then
        cont <= cont + 1;
      end if;
    end if;
  end process;
  q <= std_logic_vector(cont);
end architecture;
