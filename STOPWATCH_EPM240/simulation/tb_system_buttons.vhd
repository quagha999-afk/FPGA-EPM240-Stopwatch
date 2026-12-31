
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_system_buttons is
end tb_system_buttons;


architecture simulation of tb_system_buttons is

    constant CLK_PERIOD : TIME := 100 us;

    signal clk : STD_LOGIC := '0';
    signal rst : STD_LOGIC := '0';

    signal btn_start_raw : STD_LOGIC := '0';
    signal btn_mode_raw  : STD_LOGIC := '0';
    signal btn_min_raw   : STD_LOGIC := '0';
    signal btn_sec_raw   : STD_LOGIC := '0';

    signal min_tens  : STD_LOGIC_VECTOR(3 downto 0);
    signal min_units : STD_LOGIC_VECTOR(3 downto 0);
    signal sec_tens  : STD_LOGIC_VECTOR(3 downto 0);
    signal sec_units : STD_LOGIC_VECTOR(3 downto 0);

    signal running : STD_LOGIC;
    signal mode_up : STD_LOGIC;

begin

    -- CLOCK 10 KHz

    clk <= not clk after CLK_PERIOD / 2;


    -- KHOI TAO DONG HO

    DUT : entity work.stopwatch_top

        generic map (
            CLK_HZ => 10000,
            DEBOUNCE_MS => 3,
            ACTIVE_LOW => false
        )

        port map (
            clk => clk,
            rst => rst,

            btn_start_raw => btn_start_raw,
            btn_mode_raw => btn_mode_raw,
            btn_min_raw => btn_min_raw,
            btn_sec_raw => btn_sec_raw,

            min_tens => min_tens,
            min_units => min_units,
            sec_tens => sec_tens,
            sec_units => sec_units,

            running => running,
            mode_up => mode_up
        );


    -- CHUONG TRINH KIEM THU

    stimulus : process

        -- GIA LAP MOT LAN NHAN NUT

        procedure press(signal b : out STD_LOGIC) is
        begin

            b <= '1';
            wait for 5 ms;

            b <= '0';
            wait for 5 ms;

        end procedure;

    begin

        -- RESET

        rst <= '1';
        wait for 5 * CLK_PERIOD;

        rst <= '0';
        wait for 5 ms;


        -- TEST SETUP 00:02

        press(btn_sec_raw);
        press(btn_sec_raw);

        assert sec_units = "0010"
        report "ERROR: SETUP 00:02"
        severity failure;


        -- CHUYEN SANG DEM LUI

        press(btn_mode_raw);

        assert mode_up = '0'
        report "ERROR: MODE DOWN"
        severity failure;


        -- START DEM LUI

        press(btn_start_raw);

        assert running = '1'
        report "ERROR: START COUNTDOWN"
        severity failure;


        -- DOI DEN KHI DEM VE 00:00

        wait until running = '0' for 3 sec;

        assert running = '0'
        report "ERROR: COUNTDOWN TIMEOUT"
        severity failure;


        assert min_tens = "0000" and
               min_units = "0000" and
               sec_tens = "0000" and
               sec_units = "0000"

        report "ERROR: COUNTDOWN RESULT"
        severity failure;


        report "BUTTON COUNTDOWN TEST PASSED"
        severity note;


        -- RESET LAN HAI

        rst <= '1';
        wait for 5 * CLK_PERIOD;

        rst <= '0';
        wait for 5 ms;


        -- START DEM TIEN

        press(btn_start_raw);

        wait until sec_units = "0001" for 2 sec;

        assert sec_units = "0001"
        report "ERROR: COUNT UP"
        severity failure;


        -- STOP

        press(btn_start_raw);

        assert running = '0'
        report "ERROR: STOP"
        severity failure;


        report "FULL BUTTON STOPWATCH TEST PASSED"
        severity note;

        wait;

    end process;

end simulation;
