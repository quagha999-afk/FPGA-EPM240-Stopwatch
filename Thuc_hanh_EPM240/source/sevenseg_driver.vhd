
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity sevenseg_driver is

    generic (
        CLK_HZ  : positive := 50000000;
        SCAN_HZ : positive := 1000
    );

    port (
        clk : in STD_LOGIC;
        rst : in STD_LOGIC;

        min_tens  : in STD_LOGIC_VECTOR(3 downto 0);
        min_units : in STD_LOGIC_VECTOR(3 downto 0);
        sec_tens  : in STD_LOGIC_VECTOR(3 downto 0);
        sec_units : in STD_LOGIC_VECTOR(3 downto 0);

        seg : out STD_LOGIC_VECTOR(7 downto 0);

        digit_en : out STD_LOGIC_VECTOR(3 downto 0);

        colon : out STD_LOGIC
    );

end sevenseg_driver;


architecture Behavioral of sevenseg_driver is

    constant SCAN_DIV : positive := CLK_HZ / SCAN_HZ;

    signal scan_count :
        INTEGER range 0 to SCAN_DIV - 1 := 0;

    signal digit_sel :
        UNSIGNED(1 downto 0) := "00";

    signal digit_value :
        STD_LOGIC_VECTOR(3 downto 0);

    signal d3, d2, d1, d0 : STD_LOGIC;

begin

    ------------------------------------------------
    -- 1. BO DEM QUET LED
    ------------------------------------------------

    process(clk, rst)
    begin

        if rst = '1' then

            scan_count <= 0;
            digit_sel <= "00";

        elsif rising_edge(clk) then

            if scan_count = SCAN_DIV - 1 then

                scan_count <= 0;
                digit_sel <= digit_sel + 1;

            else

                scan_count <= scan_count + 1;

            end if;

        end if;

    end process;


    ------------------------------------------------
    -- 2. CHON 4 CHU SO
    ------------------------------------------------

    process(rst, digit_sel,
            min_tens, min_units,
            sec_tens, sec_units)

    begin

        if rst = '1' then

            digit_value <= "0000";
            digit_en <= "0000";

        else

            case digit_sel is

                when "00" =>

                    digit_value <= sec_units;
                    digit_en <= "0001";

                when "01" =>

                    digit_value <= sec_tens;
                    digit_en <= "0010";

                when "10" =>

                    digit_value <= min_units;
                    digit_en <= "0100";

                when others =>

                    digit_value <= min_tens;
                    digit_en <= "1000";

            end case;

        end if;

    end process;


    ------------------------------------------------
    -- 3. GIAI MA LED 7 DOAN BANG BOOLEAN
    -- COMMON ANODE
    -- 0 = SANG
    -- 1 = TAT
    ------------------------------------------------

    d3 <= digit_value(3);
    d2 <= digit_value(2);
    d1 <= digit_value(1);
    d0 <= digit_value(0);


    -- A
    seg(6) <= '1' when rst = '1' else
        (d2 and not d0 and not d1) or
        (d0 and not d1 and not d2 and not d3);


    -- B
    seg(5) <= '1' when rst = '1' else
        (d0 and d2 and not d1) or
        (d1 and d2 and not d0);


    -- C
    seg(4) <= '1' when rst = '1' else
        d1 and not d0 and not d2;


    -- D
    seg(3) <= '1' when rst = '1' else
        (d0 and d1 and d2) or
        (d2 and not d0 and not d1) or
        (d0 and not d1 and not d2 and not d3);


    -- E
    seg(2) <= '1' when rst = '1' else
        d0 or (d2 and not d1);


    -- F
    seg(1) <= '1' when rst = '1' else
        (d0 and d1) or
        (d1 and not d2) or
        (d0 and not d2 and not d3);


    -- G
    seg(0) <= '1' when rst = '1' else
        (d0 and d1 and d2) or
        (not d1 and not d2 and not d3);


    -- DP LUON TAT
    seg(7) <= '1';


    ------------------------------------------------
    -- 4. DAU HAI CHAM
    ------------------------------------------------

    colon <= '1';

end Behavioral;
