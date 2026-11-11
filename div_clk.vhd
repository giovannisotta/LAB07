library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity div_clk is
    port (
        clk_in  : in  std_logic;
        clk_out : out std_logic
    );
end entity;

architecture comportamento of div_clk is
    -- declarações: signals, constants, types
	 constant CLK_HZ : integer := 50000000;
	 constant F_OUT  : integer := 1000;
	 constant LIMITE : integer	:= CLK_HZ / (2 * F_OUT) - 1;
	 signal 	 cont	  : integer range 0 to LIMITE := 0;
	 signal	 clk_int: std_logic := '0'; 
begin
    -- código concorrente e processes
    process (clk_in)
    begin
        if rising_edge(clk_in) then
            if cont = LIMITE then
					cont <= 0;
					clk_int <= not clk_int;
				else
					cont <= cont + 1;
				end if;
        end if;
    end process;
	 clk_out <= clk_int;
end architecture;
