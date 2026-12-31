
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_stopwatch is
end tb_stopwatch;

architecture simulation of tb_stopwatch is

    constant CLK_PERIOD : TIME := 20 ns;

    signal clk : STD_LOGIC := '0';
    signal rst : STD_LOGIC := '0';

    signal tick_1s : STD_LOGIC := '0';

    signal start_pulse : STD_LOGIC := '0';
    signal mode_pulse : STD_LOGIC := '0';
    signal set_min_pulse : STD_LOGIC := '0';
    signal set_sec_pulse : STD_LOGIC := '0';

    signal min_tens : STD_LOGIC_VECTOR(3 downto 0);
    signal min_units : STD_LOGIC_VECTOR(3 downto 0);
    signal sec_tens : STD_LOGIC_VECTOR(3 downto 0);
    signal sec_units : STD_LOGIC_VECTOR(3 downto 0);

    signal running : STD_LOGIC;
    signal mode_up : STD_LOGIC;

begin

    -- KHOI TAO CLOCK 50 MHz
    clk_process : process
    begin

        while now < 20 us loop

            clk <= '0';
            wait for CLK_PERIOD / 2;

            clk <= '1';
            wait for CLK_PERIOD / 2;

        end loop;

        wait;

    end process;


    -- KET NOI MODULE CHINH
    DUT : entity work.stopwatch_core

        port map (

            clk => clk,
            rst => rst,

            tick_1s => tick_1s,

            start_pulse => start_pulse,
            mode_pulse => mode_pulse,
            set_min_pulse => set_min_pulse,
            set_sec_pulse => set_sec_pulse,

            min_tens => min_tens,
            min_units => min_units,
            sec_tens => sec_tens,
            sec_units => sec_units,

            running => running,
            mode_up => mode_up

        );


    -- CAC THAO TAC KIEM THU
    stimulus : process

        procedure press(signal p : out STD_LOGIC) is
        begin
            p <= '1';
            wait for CLK_PERIOD;

            p <= '0';
            wait for CLK_PERIOD;
        end procedure;

        procedure tick_once is
        begin
            tick_1s <= '1';
            wait for CLK_PERIOD;

            tick_1s <= '0';
            wait for CLK_PERIOD;
        end procedure;

    begin

        -- RESET
        rst <= '1';
        wait for 3 * CLK_PERIOD;

        rst <= '0';
        wait for 2 * CLK_PERIOD;


        -- SETUP 02:05
        for i in 1 to 2 loop
            press(set_min_pulse);
        end loop;

        for i in 1 to 5 loop
            press(set_sec_pulse);
        end loop;

        wait for CLK_PERIOD;

        assert min_tens = "0000" and
               min_units = "0010" and
               sec_tens = "0000" and
               sec_units = "0101"
        report "ERROR: SETUP 02:05"
        severity failure;


        -- CHUYEN SANG DEM LUI
        press(mode_pulse);

        assert mode_up = '0'
        report "ERROR: MODE DOWN"
        severity failure;


        -- START
        press(start_pulse);

        assert running = '1'
        report "ERROR: START"
        severity failure;


        -- SAU 1 GIAY: 02:04
        tick_once;

        assert min_units = "0010" and
               sec_units = "0100"
        report "ERROR: 02:04"
        severity failure;


        -- STOP
        press(start_pulse);

        assert running = '0'
        report "ERROR: STOP"
        severity failure;


        -- THOI GIAN KHONG DOI KHI DANG STOP
        tick_once;

        assert min_units = "0010" and
               sec_units = "0100"
        report "ERROR: STOP HOLD"
        severity failure;


        -- START LAI
        press(start_pulse);

        -- DEM DEN 00:00
        for i in 1 to 124 loop
            tick_once;
        end loop;

        assert min_tens = "0000" and
               min_units = "0000" and
               sec_tens = "0000" and
               sec_units = "0000"
        report "ERROR: COUNT DOWN TO ZERO"
        severity failure;

        assert running = '0'
        report "ERROR: AUTO STOP"
        severity failure;


        -- RESET LAI
        rst <= '1';
        wait for 2 * CLK_PERIOD;
        rst <= '0';
        wait for 2 * CLK_PERIOD;


        -- KIEM TRA DEM TIEN
        press(start_pulse);

        tick_once;

        assert sec_units = "0001"
        report "ERROR: COUNT UP"
        severity failure;


        report "ALL TESTS PASSED"
        severity note;

        wait;

    end process;

end simulation;
