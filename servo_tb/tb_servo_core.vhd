library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_servo_core is
end tb_servo_core;

architecture Behavioral of tb_servo_core is
    signal clk       : std_logic := '0';
    signal rst_n     : std_logic := '0';
    signal en        : std_logic := '0';
    signal period_us : unsigned(15 downto 0) := to_unsigned(20000, 16);
    signal pulse_us  : unsigned(15 downto 0) := to_unsigned(1000, 16);
    signal servo_out : std_logic;
    signal done      : std_logic;

    constant CLK_PERIOD : time := 10 ns; -- 100 MHz
begin
    -- Clock 100 MHz
    clk <= not clk after CLK_PERIOD / 2;

    uut: entity work.servo_core
        generic map (
            CLK_FREQ_HZ => 100_000_000,
            TICK_US_HZ  => 1_000_000
        )
        port map (
            clk       => clk,
            rst_n     => rst_n,
            en        => en,
            period_us => period_us,
            pulse_us  => pulse_us,
            servo_out => servo_out,
            done      => done
        );

    stim_proc: process
    begin
        -- Reset
        rst_n <= '0';
        en    <= '0';
        wait for 100 ns;
        rst_n <= '1';
        en    <= '1';

        -- Test 1: 1000 us (0 do)
        pulse_us <= to_unsigned(1000, 16);
        wait until done = '1';
        wait until done = '0';

        -- Test 2: 1500 us (90 do)
        pulse_us <= to_unsigned(1500, 16);
        wait until done = '1';
        wait until done = '0';

        -- Test 3: 2000 us (180 do)
        pulse_us <= to_unsigned(2000, 16);
        wait until done = '1';
        wait until done = '0';
        
        -- Test 4: Chung minh do phan giai 1 us (1501 us)
        pulse_us <= to_unsigned(1501, 16);
        wait until done = '1';
        wait until done = '0';

        report "MO PHONG SERVO_CORE HOAN TAT" severity note;
        wait;
    end process;

    -- Tu dong do do rong xung va chu ky, in ra Tcl Console
    meas_proc: process
        variable t_rise      : time := 0 ns;
        variable t_fall      : time := 0 ns;
        variable t_prev_rise : time := 0 ns;
        variable pulse_w     : time;
        variable period_w    : time;
        variable idx         : integer := 0;
    begin
        wait until rst_n = '1' and en = '1';
        loop
            wait until rising_edge(servo_out);
            t_rise := now;
            idx    := idx + 1;
            if t_prev_rise > 0 ns then
                period_w := t_rise - t_prev_rise;
                report "Chu ky " & integer'image(idx - 1) &
                       " | Period = " & time'image(period_w) severity note;
            end if;
            t_prev_rise := t_rise;

            wait until falling_edge(servo_out);
            t_fall  := now;
            pulse_w := t_fall - t_rise;
            report "Chu ky " & integer'image(idx) &
                   " | Pulse width = " & time'image(pulse_w) severity note;
        end loop;
    end process;

end Behavioral;
