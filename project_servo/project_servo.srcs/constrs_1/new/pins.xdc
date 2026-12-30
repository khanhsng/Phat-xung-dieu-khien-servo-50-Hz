## 1. Clock he thong 100 MHz (sys_clock)
set_property -dict { PACKAGE_PIN E3  IOSTANDARD LVCMOS33 } [get_ports { sys_clock }];
# Khong can create_clock vi clk_wiz_0 da tu tao rang buoc clock noi bo (tranh trung 2 clock trong Timing)

## 2. Nut nhan Reset (active-low) -> noi vao cong 'reset' tren so do
set_property -dict { PACKAGE_PIN C2  IOSTANDARD LVCMOS33 } [get_ports { reset }];

## 3. USB-UART (dung chieu theo Arty-A7-35-Master.xdc)
set_property -dict { PACKAGE_PIN D10 IOSTANDARD LVCMOS33 } [get_ports { usb_uart_txd }]; # Sch=uart_rxd_out (FPGA TX -> FTDI RX)
set_property -dict { PACKAGE_PIN A9  IOSTANDARD LVCMOS33 } [get_ports { usb_uart_rxd }]; # Sch=uart_txd_in  (FTDI TX -> FPGA RX)

## 4. Ngo ra tin hieu Servo 50 Hz -> Pmod Header JD Pin 1 (JD1)
set_property -dict { PACKAGE_PIN D4  IOSTANDARD LVCMOS33 } [get_ports { servo_out }];
