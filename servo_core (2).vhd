library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity servo_core is
    generic (
        CLK_FREQ_HZ : integer := 100_000_000; -- Clock h? th?ng 100 MHz
        TICK_US_HZ  : integer := 1_000_000    -- T?o tick 1 us (1 MHz)
    );
    port (
        clk       : in  std_logic;
        rst_n     : in  std_logic;
        en        : in  std_logic;
        period_us : in  unsigned(15 downto 0); -- M?c ??nh 20000 (20 ms)
        pulse_us  : in  unsigned(15 downto 0); -- 1000..2000 (1..2 ms)
        servo_out : out std_logic;
        done      : out std_logic
    );
end servo_core;

architecture Behavioral of servo_core is
    constant DIV_MAX : integer := (CLK_FREQ_HZ / TICK_US_HZ) - 1; -- 99
    signal div_cnt   : integer range 0 to DIV_MAX := 0;
    signal tick_1us  : std_logic := '0';
    signal us_cnt    : unsigned(15 downto 0) := (others => '0');
    signal pulse_reg : unsigned(15 downto 0) := to_unsigned(1500, 16);
begin
    -- B? chia t?n 100 MHz -> 1 MHz (tick 1 us)
    process(clk)
    begin
        if rising_edge(clk) then
            if rst_n = '0' or en = '0' then
                div_cnt  <= 0;
                tick_1us <= '0';
            elsif div_cnt = DIV_MAX then
                div_cnt  <= 0;
                tick_1us <= '1';
            else
                div_cnt  <= div_cnt + 1;
                tick_1us <= '0';
            end if;
        end if;
    end process;

    -- B? ??m chu k? 20000 us và phát xung ?i?u khi?n servo
    process(clk)
    begin
        if rising_edge(clk) then
            if rst_n = '0' or en = '0' then
                us_cnt    <= (others => '0');
                pulse_reg <= to_unsigned(1500, 16);
                servo_out <= '0';
                done      <= '0';
            else
                done <= '0';
                if tick_1us = '1' then
                    if us_cnt >= period_us - 1 then
                        us_cnt    <= (others => '0');
                        pulse_reg <= pulse_us; -- C?p nh?t ?? r?ng xung an toàn ? ??u chu k? m?i
                        done      <= '1';
                    else
                        us_cnt <= us_cnt + 1;
                    end if;

                    if us_cnt < pulse_reg then
                        servo_out <= '1';
                    else
                        servo_out <= '0';
                    end if;
                end if;
            end if;
        end if;
    end process;
end Behavioral;
