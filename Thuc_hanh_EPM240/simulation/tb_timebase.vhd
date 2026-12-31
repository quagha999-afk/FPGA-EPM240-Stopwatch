
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_timebase is
end tb_timebase;


architecture simulation of tb_timebase is

    constant CLK_PERIOD : TIME := 20 ns;

    signal clk : STD_LOGIC := '0';
    signal rst : STD_LOGIC := '0';
    signal tick_1s : STD_LOGIC;

begin

    -- Tao clock 50 MHz
    clk <= not clk after CLK_PERIOD / 2;


    -- Goi module timebase
    DUT : entity work.timebase

        generic map (
            CLK_HZ => 10
        )

        port map (
            clk => clk,
            rst => rst,
            tick_1s => tick_1s
        );


    -- Kiem thu
    stimulus : process

    begin

        -- RESET
        rst <= '1';
        wait for 2 * CLK_PERIOD;

        rst <= '0';

        -- Kiem tra 9 chu ky dau
        for i in 1 to 9 loop

            wait until rising_edge(clk);
            wait for 1 ns;

            assert tick_1s = '0'
            report "ERROR: TICK APPEARED TOO EARLY"
            severity failure;

        end loop;


        -- Chu ky thu 10
        wait until rising_edge(clk);
        wait for 1 ns;

        assert tick_1s = '1'
        report "ERROR: TICK NOT GENERATED"
        severity failure;


        -- Kiem tra xung chi ton tai 1 chu ky
        wait until rising_edge(clk);
        wait for 1 ns;

        assert tick_1s = '0'
        report "ERROR: TICK WIDTH INCORRECT"
        severity failure;


        -- Kiem tra chu ky thu hai
        for i in 1 to 8 loop

            wait until rising_edge(clk);
            wait for 1 ns;

            assert tick_1s = '0'
            report "ERROR: SECOND TICK TOO EARLY"
            severity failure;

        end loop;


        wait until rising_edge(clk);
        wait for 1 ns;

        assert tick_1s = '1'
        report "ERROR: SECOND TICK MISSING"
        severity failure;


        report "TIMEBASE TEST PASSED"
        severity note;

        wait;

    end process;

end simulation;
