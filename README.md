# FPGA Servo Control

## 1. Giới thiệu

**Đề tài:** Phát xung điều khiển servo 50 Hz, độ rộng 1–2 ms (độ phân giải 1 µs).

- **Trường:** Học viện Kỹ thuật Mật mã
- **Môn học:** Thiết kế hệ thống nhúng
- **Sinh viên:** Nguyễn Duy Khánh
- **Mã sinh viên:** DT070125
- **Lớp:** DT7A
- **Giảng viên:** ThS. Nguyễn Thanh Ngọc

## 2. Mô tả dự án

Thiết kế hệ thống điều khiển servo MG996R trên FPGA Arty A7-35T, sử dụng MicroBlaze kết hợp với IP tự thiết kế bằng VHDL thông qua giao tiếp AXI4-Lite.

Người dùng có thể nhập góc quay hoặc độ rộng xung thông qua UART để điều khiển servo.

## 3. Thông số kỹ thuật

| Thông số | Giá trị |
|---|---|
| FPGA | Arty A7-35T |
| Bộ xử lý | MicroBlaze |
| Servo | MG996R |
| Clock | 100 MHz |
| Tần số PWM | 50 Hz |
| Chu kỳ | 20 ms |
| Độ rộng xung | 1000–2000 µs |
| Độ phân giải | 1 µs |
| UART | 9600 baud |

## 4. Công cụ sử dụng

- Vivado 2022.2
- Vitis 2022.2
- VHDL và C

## 5. Cấu trúc dự án

- `ip_repo`: IP điều khiển servo.
- `project_servo`: Thiết kế hệ thống MicroBlaze.
- `servo_tb`: Mô phỏng và kiểm thử.
- `vitis`: Chương trình điều khiển C.
- `report`: Báo cáo đề tài.

## 6. Hướng dẫn sử dụng

1. Mở dự án trên Vivado.
2. Thêm thư mục `ip_repo` vào IP Repository.
3. Generate Bitstream và Export Hardware.
4. Mở Vitis, biên dịch và nạp chương trình C.
5. Kết nối Serial Terminal với baud rate 9600.
6. Nhập góc từ 0–180 hoặc độ rộng xung từ 1000–2000 µs.

## 7. Kết quả đạt được

- ✅ Thiết kế thành công IP điều khiển servo.
- ✅ Tích hợp IP với MicroBlaze.
- ✅ Mô phỏng đạt tần số 50 Hz và độ phân giải 1 µs.
- ✅ Điều khiển servo thực tế qua UART.

## 8. Tài liệu tham khảo

- [Digilent Arty Reference Manual](https://digilent.com/reference/_media/reference/programmable-logic/arty/arty_rm.pdf)
- [MicroBlaze Reference Guide](https://docs.amd.com/r/en-US/ug984-vivado-microblaze-ref/Guide-Contents)
- [AXI UART Lite](https://docs.amd.com/v/u/en-US/pg142-axi-uartlite)
