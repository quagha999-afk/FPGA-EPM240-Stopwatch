
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_system_sevenseg is
end tb_system_sevenseg;


architecture simulation of tb_system_sevenseg is

    constant CLK_PERIOD : TIME := 100 us;

    signal clk : STD_LOGIC := '0';
    signal rst : STD_LOGIC := '0';

    -- 4 nut nhan
    signal btn_start_raw : STD_LOGIC := '0';
    signal btn_mode_raw  : STD_LOGIC := '0';
    signal btn_min_raw   : STD_LOGIC := '0';
    signal btn_sec_raw   : STD_LOGIC := '0';

    -- LED 7 doan COMMON ANODE
    signal seg : STD_LOGIC_VECTOR(7 downto 0);
    signal digit_en : STD_LOGIC_VECTOR(3 downto 0);
    signal colon : STD_LOGIC;

    -- Trang thai dong ho
    signal running : STD_LOGIC;
    signal mode_up : STD_LOGIC;

begin

    ------------------------------------------------
    -- 1. CLOCK 10 KHz
    ------------------------------------------------

    clk <= not clk after CLK_PERIOD / 2;


    ------------------------------------------------
    -- 2. KHOI TAO DONG HO
    ------------------------------------------------

    DUT : entity work.stopwatch_top

        generic map (
            CLK_HZ => 10000,
            DEBOUNCE_MS => 3,
            ACTIVE_LOW => false,
            SCAN_HZ => 1000
        )

        port map (
            clk => clk,
            rst => rst,

            btn_start_raw => btn_start_raw,
            btn_mode_raw => btn_mode_raw,
            btn_min_raw => btn_min_raw,
            btn_sec_raw => btn_sec_raw,

            seg => seg,
            digit_en => digit_en,
            colon => colon,

            running => running,
            mode_up => mode_up
        );


    ------------------------------------------------
    -- 3. CHUONG TRINH KIEM THU
    ------------------------------------------------

    stimulus : process

        variable timeout_count : INTEGER := 0;


        ------------------------------------------------
        -- THU TUC NHAN NUT
        ------------------------------------------------

        procedure press(signal b : out STD_LOGIC) is

        begin

            b <= '1';
            wait for 5 ms;

            b <= '0';
            wait for 5 ms;

        end procedure;


        ------------------------------------------------
        -- KIEM TRA MOT CHU SO LED
        -- COMMON ANODE: 0 = SANG, 1 = TAT
        ------------------------------------------------

        procedure check_digit(

            constant expected_select :
                in STD_LOGIC_VECTOR(3 downto 0);

            constant expected_pattern :
                in STD_LOGIC_VECTOR(6 downto 0)

        ) is

            variable count : INTEGER := 0;

        begin

            while (digit_en /= expected_select) and
                  (count < 100) loop

                wait until rising_edge(clk);

                count := count + 1;

            end loop;

            wait for 1 ns;

            assert digit_en = expected_select

            report "ERROR: DIGIT SELECT"

            severity failure;


            assert seg(6 downto 0) = expected_pattern

            report "ERROR: SEGMENT DATA"

            severity failure;

        end procedure;


    begin

        ------------------------------------------------
        -- TEST 1: RESET
        ------------------------------------------------

        rst <= '1';

        wait for 1 ms;

        rst <= '0';

        wait for 5 ms;


        ------------------------------------------------
        -- TEST 2: SETUP 00:02
        ------------------------------------------------

        press(btn_sec_raw);
        press(btn_sec_raw);


        -- KIEM TRA HANG DON VI GIAY = 2
        -- COMMON ANODE: SO 2 = 0010010

        check_digit(
            "0001",
            "0010010"
        );


        report "SETUP 00:02 TEST PASSED"

        severity note;


        ------------------------------------------------
        -- TEST 3: CHUYEN DEM LUI
        ------------------------------------------------

        press(btn_mode_raw);


        assert mode_up = '0'

        report "ERROR: MODE DOWN"

        severity failure;


        report "MODE DOWN TEST PASSED"

        severity note;


        ------------------------------------------------
        -- TEST 4: START DEM LUI
        ------------------------------------------------

        press(btn_start_raw);


        assert running = '1'

        report "ERROR: START COUNTDOWN"

        severity failure;


        ------------------------------------------------
        -- TEST 5: DOI VE 00:00
        ------------------------------------------------

        timeout_count := 0;

        while (running /= '0') and
              (timeout_count < 30000) loop

            wait until rising_edge(clk);

            timeout_count := timeout_count + 1;

        end loop;


        wait for 1 ns;


        assert running = '0'

        report "ERROR: COUNTDOWN TIMEOUT"

        severity failure;


        -- KIEM TRA CA 4 CHU SO DEU LA 0
        -- COMMON ANODE: SO 0 = 0000001

        check_digit("0001", "0000001");
        check_digit("0010", "0000001");
        check_digit("0100", "0000001");
        check_digit("1000", "0000001");


        report "COUNTDOWN 00:00 TEST PASSED"

        severity note;


        ------------------------------------------------
        -- TEST 6: RESET
        ------------------------------------------------

        rst <= '1';

        wait for 1 ms;

        rst <= '0';

        wait for 5 ms;


        assert mode_up = '1'

        report "ERROR: RESET MODE"

        severity failure;


        ------------------------------------------------
        -- TEST 7: DEM TIEN
        ------------------------------------------------

        press(btn_start_raw);


        assert running = '1'

        report "ERROR: START COUNT UP"

        severity failure;


        -- DOI 1.1 GIAY DE DONG HO DEM DEN 00:01

        wait for 1100 ms;


        -- KIEM TRA HANG DON VI GIAY = 1
        -- COMMON ANODE: SO 1 = 1001111

        check_digit(
            "0001",
            "1001111"
        );


        assert running = '1'

        report "ERROR: COUNT UP STOPPED"

        severity failure;


        report "COUNT UP 00:01 TEST PASSED"

        severity note;


        ------------------------------------------------
        -- TEST 8: STOP
        ------------------------------------------------

        press(btn_start_raw);

        wait for 1 ns;


        assert running = '0'

        report "ERROR: STOP"

        severity failure;


        report "START STOP TEST PASSED"

        severity note;


        ------------------------------------------------
        -- TEST 9: COLON
        ------------------------------------------------

        assert colon = '1'

        report "ERROR: COLON"

        severity failure;


        report "COLON TEST PASSED"

        severity note;


        ------------------------------------------------
        -- KET QUA CUOI CUNG
        ------------------------------------------------

        report "ALL SEVEN SEGMENT SYSTEM TESTS PASSED"

        severity note;


        wait;

    end process;

end simulation;
