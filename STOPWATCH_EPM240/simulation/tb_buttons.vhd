
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_buttons is
end tb_buttons;


architecture simulation of tb_buttons is

    constant CLK_PERIOD : TIME := 100 us;

    signal clk : STD_LOGIC := '0';
    signal rst : STD_LOGIC := '0';

    signal btn_start_raw : STD_LOGIC := '0';
    signal btn_mode_raw  : STD_LOGIC := '0';
    signal btn_min_raw   : STD_LOGIC := '0';
    signal btn_sec_raw   : STD_LOGIC := '0';

    signal start_pulse   : STD_LOGIC;
    signal mode_pulse    : STD_LOGIC;
    signal set_min_pulse : STD_LOGIC;
    signal set_sec_pulse : STD_LOGIC;

    signal start_count : INTEGER := 0;
    signal mode_count  : INTEGER := 0;
    signal min_count   : INTEGER := 0;
    signal sec_count   : INTEGER := 0;

begin

    -- CLOCK

    clk <= not clk after CLK_PERIOD / 2;


    -- GOI MODULE BUTTONS

    DUT : entity work.buttons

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

            start_pulse => start_pulse,
            mode_pulse => mode_pulse,
            set_min_pulse => set_min_pulse,
            set_sec_pulse => set_sec_pulse
        );


    -- DEM SO LAN NHAN CAC NUT

    process(clk)

    begin

        if rising_edge(clk) then

            if rst = '1' then

                start_count <= 0;
                mode_count <= 0;
                min_count <= 0;
                sec_count <= 0;

            else

                if start_pulse = '1' then
                    start_count <= start_count + 1;
                end if;

                if mode_pulse = '1' then
                    mode_count <= mode_count + 1;
                end if;

                if set_min_pulse = '1' then
                    min_count <= min_count + 1;
                end if;

                if set_sec_pulse = '1' then
                    sec_count <= sec_count + 1;
                end if;

            end if;

        end if;

    end process;


    -- CHUONG TRINH KIEM THU

    stimulus : process

    begin

        -- RESET

        rst <= '1';
        wait for 5 * CLK_PERIOD;

        rst <= '0';
        wait for 2 ms;


        -- TEST NUT START

        btn_start_raw <= '1';
        wait for 5 ms;

        assert start_count = 1
        report "ERROR: START BUTTON"
        severity failure;

        btn_start_raw <= '0';
        wait for 5 ms;


        -- TEST NUT MODE

        btn_mode_raw <= '1';
        wait for 5 ms;

        assert mode_count = 1
        report "ERROR: MODE BUTTON"
        severity failure;

        btn_mode_raw <= '0';
        wait for 5 ms;


        -- TEST NUT TANG PHUT

        btn_min_raw <= '1';
        wait for 5 ms;

        assert min_count = 1
        report "ERROR: MIN BUTTON"
        severity failure;

        btn_min_raw <= '0';
        wait for 5 ms;


        -- TEST NUT TANG GIAY

        btn_sec_raw <= '1';
        wait for 5 ms;

        assert sec_count = 1
        report "ERROR: SEC BUTTON"
        severity failure;

        btn_sec_raw <= '0';
        wait for 5 ms;


        -- KET QUA CUOI CUNG

        assert start_count = 1 and
               mode_count = 1 and
               min_count = 1 and
               sec_count = 1

        report "ERROR: BUTTON COUNT"
        severity failure;


        report "ALL FOUR BUTTONS TEST PASSED"
        severity note;

        wait;

    end process;

end simulation;
