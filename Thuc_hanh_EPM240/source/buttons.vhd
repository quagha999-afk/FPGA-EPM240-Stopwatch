
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity buttons is

    generic (
        CLK_HZ      : positive := 50000000;
        DEBOUNCE_MS : positive := 20;
        ACTIVE_LOW  : boolean := true
    );

    port (
        clk : in STD_LOGIC;
        rst : in STD_LOGIC;

        btn_start_raw : in STD_LOGIC;
        btn_mode_raw  : in STD_LOGIC;
        btn_min_raw   : in STD_LOGIC;
        btn_sec_raw   : in STD_LOGIC;

        start_pulse   : out STD_LOGIC;
        mode_pulse    : out STD_LOGIC;
        set_min_pulse : out STD_LOGIC;
        set_sec_pulse : out STD_LOGIC
    );

end buttons;


architecture Behavioral of buttons is

    -- CHIA CLOCK CHUNG 1 ms

    constant SAMPLE_DIV : positive := CLK_HZ / 1000;

    signal sample_count :
        integer range 0 to SAMPLE_DIV - 1 := 0;


    -- 4 NUT NHAN

    signal btn_active : STD_LOGIC_VECTOR(3 downto 0);

    signal btn_meta : STD_LOGIC_VECTOR(3 downto 0)
        := (others => '0');

    signal btn_sync : STD_LOGIC_VECTOR(3 downto 0)
        := (others => '0');

    signal stable_pressed : STD_LOGIC_VECTOR(3 downto 0)
        := (others => '0');


    -- BO DEM CHONG DOI RIENG CHO TUNG NUT

    type debounce_array is array (0 to 3) of
        integer range 0 to DEBOUNCE_MS - 1;

    signal debounce_count : debounce_array :=
        (others => 0);


    -- XUNG NHAN

    signal pulse_reg : STD_LOGIC_VECTOR(3 downto 0)
        := (others => '0');


begin

    -- CHUYEN DOI MUC LOGIC

    btn_active(0) <= not btn_start_raw
                     when ACTIVE_LOW else btn_start_raw;

    btn_active(1) <= not btn_mode_raw
                     when ACTIVE_LOW else btn_mode_raw;

    btn_active(2) <= not btn_min_raw
                     when ACTIVE_LOW else btn_min_raw;

    btn_active(3) <= not btn_sec_raw
                     when ACTIVE_LOW else btn_sec_raw;


    -- XUAT XUNG

    start_pulse   <= pulse_reg(0);
    mode_pulse    <= pulse_reg(1);
    set_min_pulse <= pulse_reg(2);
    set_sec_pulse <= pulse_reg(3);


    -- DONG BO VA CHONG DOI CHUNG

    process(clk)

        variable next_pulse :
            STD_LOGIC_VECTOR(3 downto 0);

    begin

        if rising_edge(clk) then

            if rst = '1' then

                sample_count <= 0;

                btn_meta <= (others => '0');
                btn_sync <= (others => '0');

                stable_pressed <= (others => '0');

                debounce_count <= (others => 0);

                pulse_reg <= (others => '0');

            else

                -- DONG BO 2 TANG

                btn_meta <= btn_active;
                btn_sync <= btn_meta;


                -- MAC DINH KHONG CO XUNG

                next_pulse := (others => '0');


                -- LAY MAU CHUNG MOI 1 ms

                if sample_count = SAMPLE_DIV - 1 then

                    sample_count <= 0;


                    -- XU LY 4 NUT

                    for i in 0 to 3 loop

                        if btn_sync(i) = stable_pressed(i) then

                            debounce_count(i) <= 0;

                        else

                            if debounce_count(i) =
                               DEBOUNCE_MS - 1 then

                                stable_pressed(i) <= btn_sync(i);

                                debounce_count(i) <= 0;


                                -- CHI TAO XUNG KHI NHAN

                                if btn_sync(i) = '1' then

                                    next_pulse(i) := '1';

                                end if;

                            else

                                debounce_count(i) <=
                                    debounce_count(i) + 1;

                            end if;

                        end if;

                    end loop;

                else

                    sample_count <= sample_count + 1;

                end if;


                pulse_reg <= next_pulse;

            end if;

        end if;

    end process;

end Behavioral;
