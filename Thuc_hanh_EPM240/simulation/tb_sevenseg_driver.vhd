
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_sevenseg_driver is
end tb_sevenseg_driver;


architecture simulation of tb_sevenseg_driver is

    constant CLK_PERIOD : TIME := 10 ns;
    constant SCAN_DIV_TEST : INTEGER := 10;

    signal clk : STD_LOGIC := '0';
    signal rst : STD_LOGIC := '0';

    -- 4 gia tri BCD
    signal min_tens  : STD_LOGIC_VECTOR(3 downto 0) := "0010";
    signal min_units : STD_LOGIC_VECTOR(3 downto 0) := "0011";
    signal sec_tens  : STD_LOGIC_VECTOR(3 downto 0) := "0101";
    signal sec_units : STD_LOGIC_VECTOR(3 downto 0) := "1001";

    -- Dau ra LED
    signal seg : STD_LOGIC_VECTOR(7 downto 0);
    signal digit_en : STD_LOGIC_VECTOR(3 downto 0);
    signal colon : STD_LOGIC;

begin

    ------------------------------------------------
    -- 1. CLOCK
    ------------------------------------------------

    clk <= not clk after CLK_PERIOD / 2;


    ------------------------------------------------
    -- 2. KHOI TAO MODULE LED
    ------------------------------------------------

    DUT : entity work.sevenseg_driver

        generic map (
            CLK_HZ => 1000,
            SCAN_HZ => 100
        )

        port map (
            clk => clk,
            rst => rst,

            min_tens => min_tens,
            min_units => min_units,
            sec_tens => sec_tens,
            sec_units => sec_units,

            seg => seg,
            digit_en => digit_en,
            colon => colon
        );


    ------------------------------------------------
    -- 3. CHUONG TRINH KIEM THU
    ------------------------------------------------

    stimulus : process

        -- DOI 1 CHU KY QUET

        procedure next_digit is

        begin

            for i in 1 to SCAN_DIV_TEST loop

                wait until rising_edge(clk);

            end loop;

            wait for 1 ns;

        end procedure;


    begin

        ------------------------------------------------
        -- RESET
        ------------------------------------------------

        rst <= '1';

        wait for 30 ns;

        rst <= '0';

        wait for 1 ns;


        ------------------------------------------------
        -- TEST 1: HIEN THI 23:59
        ------------------------------------------------

        -- DIG4: SO 9

        assert digit_en = "0001"
        report "ERROR: DIGIT 4 SELECT"
        severity failure;

        assert seg(6 downto 0) = "1111011"
        report "ERROR: DISPLAY NUMBER 9"
        severity failure;


        -- DIG3: SO 5

        next_digit;

        assert digit_en = "0010"
        report "ERROR: DIGIT 3 SELECT"
        severity failure;

        assert seg(6 downto 0) = "1011011"
        report "ERROR: DISPLAY NUMBER 5"
        severity failure;


        -- DIG2: SO 3

        next_digit;

        assert digit_en = "0100"
        report "ERROR: DIGIT 2 SELECT"
        severity failure;

        assert seg(6 downto 0) = "1111001"
        report "ERROR: DISPLAY NUMBER 3"
        severity failure;


        -- DIG1: SO 2

        next_digit;

        assert digit_en = "1000"
        report "ERROR: DIGIT 1 SELECT"
        severity failure;

        assert seg(6 downto 0) = "1101101"
        report "ERROR: DISPLAY NUMBER 2"
        severity failure;


        report "SEVEN SEGMENT TEST 23:59 PASSED"
        severity note;


        -- QUAY LAI DIG4

        next_digit;


        ------------------------------------------------
        -- TEST 2: HIEN THI 00:00
        ------------------------------------------------

        min_tens  <= "0000";
        min_units <= "0000";
        sec_tens  <= "0000";
        sec_units <= "0000";

        wait for 1 ns;


        for i in 0 to 3 loop

            assert seg(6 downto 0) = "1111110"
            report "ERROR: DISPLAY ZERO"
            severity failure;

            next_digit;

        end loop;


        report "SEVEN SEGMENT TEST 00:00 PASSED"
        severity note;


        ------------------------------------------------
        -- TEST 3: HIEN THI 12:34
        ------------------------------------------------

        min_tens  <= "0001";
        min_units <= "0010";
        sec_tens  <= "0011";
        sec_units <= "0100";

        wait for 1 ns;


        -- DIG4: SO 4

        assert digit_en = "0001"
        report "ERROR: DIGIT 4"
        severity failure;

        assert seg(6 downto 0) = "0110011"
        report "ERROR: DISPLAY NUMBER 4"
        severity failure;


        -- DIG3: SO 3

        next_digit;

        assert digit_en = "0010"
        report "ERROR: DIGIT 3"
        severity failure;

        assert seg(6 downto 0) = "1111001"
        report "ERROR: DISPLAY NUMBER 3"
        severity failure;


        -- DIG2: SO 2

        next_digit;

        assert digit_en = "0100"
        report "ERROR: DIGIT 2"
        severity failure;

        assert seg(6 downto 0) = "1101101"
        report "ERROR: DISPLAY NUMBER 2"
        severity failure;


        -- DIG1: SO 1

        next_digit;

        assert digit_en = "1000"
        report "ERROR: DIGIT 1"
        severity failure;

        assert seg(6 downto 0) = "0110000"
        report "ERROR: DISPLAY NUMBER 1"
        severity failure;


        report "SEVEN SEGMENT TEST 12:34 PASSED"
        severity note;


        ------------------------------------------------
        -- TEST 4: KIEM TRA DAU HAI CHAM
        ------------------------------------------------

        assert colon = '1'
        report "ERROR: COLON"
        severity failure;


        report "COLON TEST PASSED"
        severity note;


        ------------------------------------------------
        -- KET QUA CUOI CUNG
        ------------------------------------------------

        report "ALL SEVEN SEGMENT TESTS PASSED"
        severity note;


        wait;

    end process;

end simulation;
