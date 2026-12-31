
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity timebase is

    generic (
        CLK_HZ : positive := 50000000
    );

    port (
        clk     : in  STD_LOGIC;
        rst     : in  STD_LOGIC;
        tick_1s : out STD_LOGIC
    );

end timebase;


architecture Behavioral of timebase is

    signal count : integer range 0 to CLK_HZ - 1 := 0;

begin

    process(clk)

    begin

        if rising_edge(clk) then

            if rst = '1' then

                count <= 0;
                tick_1s <= '0';

            else

                if count = CLK_HZ - 1 then

                    count <= 0;
                    tick_1s <= '1';

                else

                    count <= count + 1;
                    tick_1s <= '0';

                end if;

            end if;

        end if;

    end process;

end Behavioral;
