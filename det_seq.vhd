library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity det_seq is
    port (
        clk       : in  std_logic;
        I         : in  std_logic;
        reset_n   : in  std_logic;
        en        : in  std_logic;
        S         : out std_logic;
        state_out : out std_logic_vector(2 downto 0)
    );
end entity;
architecture comportamento of det_seq is
    type tabela_t is array (0 to 7, 0 to 1) of integer range 0 to 7;
    constant PROX : tabela_t := (
      (1,0),(1,2),(1,3),(4,0),(1,5),(6,3),(7,2),(1,2)
    );

    signal state  : integer range 0 to 7 := 0;
    signal bit_i  : integer range 0 to 1;
    signal s_reg  : std_logic := '0';
begin
  bit_i <= 1 when I = '1' else 0;
  process(clk)
  begin
    if rising_edge(clk) then
      if  reset_n = '0' then
        state <= 0;
        s_reg <= '0';
      elsif en = '1' then
          state <= PROX(state, bit_i);
          if PROX(state, bit_i) = 7 then s_reg <= '1'; else s_reg <= '0'; end if;
      end if;
    end if;
  end process;
  state_out <= std_logic_vector(to_unsigned(state, 3));
  S <= s_reg;
end architecture;
