
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_system is
end tb_system;


architecture simulation of tb_system is

    constant CLK_PERIOD : TIME := 20 ns;

    signal clk : STD_LOGIC := '0';
    signal rst : STD_LOGIC := '0';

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

    -- CLOCK 50 MHz
    clk <= not clk after CLK_PERIOD / 2;


    -- KHOI TAO HE THONG
    DUT : entity work.stopwatch_top

        generic map (
            CLK_HZ => 10
        )

        port map (
            clk => clk,
            rst => rst,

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


    -- CHUONG TRINH KIEM THU
    stimulus : process

        procedure press(signal p : out STD_LOGIC) is
        begin
            p <= '1';
            wait for CLK_PERIOD;

            p <= '0';
            wait for CLK_PERIOD;
        end procedure;

    begin

        -- RESET BAN DAU
        rst <= '1';
        wait for 3 * CLK_PERIOD;

        rst <= '0';
        wait for 2 * CLK_PERIOD;


        -- CAI DAT 00:02
        press(set_sec_pulse);
        press(set_sec_pulse);

        assert sec_units = "0010"
        report "ERROR: SETUP 00:02"
        severity failure;


        -- CHUYEN SANG DEM LUI
        press(mode_pulse);

        assert mode_up = '0'
        report "ERROR: MODE DOWN"
        severity failure;


        -- BAT DAU DEM
        press(start_pulse);

        assert running = '1'
        report "ERROR: START"
        severity failure;


        -- CHO DEN KHI DONG HO TU DUNG
        wait until running = '0' for 1 us;

        assert running = '0'
        report "ERROR: COUNTDOWN TIMEOUT"
        severity failure;


        -- KIEM TRA KET QUA 00:00
        assert min_tens = "0000" and
               min_units = "0000" and
               sec_tens = "0000" and
               sec_units = "0000"
        report "ERROR: COUNTDOWN RESULT"
        severity failure;

        report "COUNTDOWN TEST PASSED"
        severity note;


        -- RESET HE THONG
        rst <= '1';
        wait for 2 * CLK_PERIOD;

        rst <= '0';
        wait for 2 * CLK_PERIOD;


        -- KIEM TRA DEM TIEN
        press(start_pulse);

        wait until sec_units = "0001" for 1 us;

        assert sec_units = "0001"
        report "ERROR: COUNT UP"
        severity failure;


        -- KIEM TRA STOP
        press(start_pulse);

        assert running = '0'
        report "ERROR: STOP"
        severity failure;


        report "INTEGRATED STOPWATCH TEST PASSED"
        severity note;

        wait;

    end process;

end simulation;
