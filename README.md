# Phát xung điều khiển servo 50 Hz trên FPGA

Đề tài môn Thiết kế hệ thống nhúng xây dựng hệ thống điều khiển servo MG996R trên FPGA Digilent Arty A7-35T. Hệ thống sử dụng bộ xử lý MicroBlaze kết hợp với IP tự thiết kế bằng VHDL thông qua giao tiếp AXI4-Lite. Người dùng nhập góc quay hoặc độ rộng xung qua UART để điều khiển servo với tần số 50 Hz, độ rộng 1–2 ms và độ phân giải 1 µs.

## Thiết bị và công cụ

- **Bo FPGA:** Digilent Arty A7-35T (`xc7a35ticsg324-1L`), xung nhịp 100 MHz.
- **Bộ xử lý:** MicroBlaze.
- **Đầu vào:** Máy tính giao tiếp qua USB-UART với tốc độ 9600 baud.
- **Đầu ra:** Servo MG996R kết nối với chân Pmod JD1.
- **Môi trường:** Vivado 2022.2, Vitis 2022.2, VHDL, C và XSim.

## Cách điều khiển

Nhập lệnh trên Vitis Serial Terminal và nhấn Enter.

| Lệnh nhập | Độ rộng xung | Góc danh định |
|---|---|---|
| 0 | 1000 µs | 0° |
| 45 | 1250 µs | 45° |
| 90 | 1500 µs | 90° |
| 135 | 1750 µs | 135° |
| 180 | 2000 µs | 180° |
| 1000–2000 | Nhập trực tiếp theo µs | Theo độ rộng thiết lập |

Các lệnh không hợp lệ sẽ bị từ chối và hệ thống giữ nguyên giá trị điều khiển trước đó.

## Các tệp trong kho

| Tệp | Chức năng |
|---|---|
| `servo_core.vhd` | Tạo xung PWM 50 Hz với độ phân giải 1 µs. |
| `servo_ip_v1_0.vhd` | Mô-đun đỉnh của IP điều khiển servo. |
| `servo_ip_v1_0_S00_AXI.vhd` | Xử lý giao tiếp AXI4-Lite và các thanh ghi điều khiển. |
| `design_1_wrapper.vhd` | Mô-đun đỉnh của hệ thống tích hợp MicroBlaze. |
| `tb_servo_core.vhd` | Testbench kiểm tra chu kỳ, độ rộng xung và độ phân giải. |
| `pins.xdc` | Gán chân I/O, clock, reset, UART và tín hiệu PWM. |
| `servo.c` | Tiếp nhận lệnh UART, quy đổi góc và ghi dữ liệu vào IP. |

## Mô phỏng và nạp lên bo

1. Mở dự án trong Vivado 2022.2 và chọn linh kiện `xc7a35ticsg324-1L`.
2. Thêm thư mục `ip_repo` vào **IP Repository** để nhận diện IP điều khiển servo.
3. Mở dự án `servo_tb`, chọn `tb_servo_core` làm mô-đun mô phỏng và chạy **Run Behavioral Simulation** trong 102 ms.
4. Mở dự án `project_servo`, kiểm tra Block Design và chạy **Validate Design**.
5. Chạy **Synthesis → Implementation → Generate Bitstream**, sau đó xuất phần cứng dưới dạng tệp `.xsa` có kèm bitstream.
6. Mở Vitis 2022.2, tạo Platform và Application Project, biên dịch và nạp chương trình `servo.c` lên MicroBlaze.
7. Nối dây tín hiệu servo vào JD1 (D4), cấp nguồn 5 V đủ dòng cho servo và nối chung GND với FPGA.
8. Mở **Vitis Serial Terminal**, thiết lập tốc độ 9600 baud và nhập lệnh điều khiển.

## Kết quả

Trong lần mô phỏng 102 ms, testbench ghi nhận năm chu kỳ hoàn chỉnh có độ dài **20 ms**, tương ứng tần số **50 Hz**. Các độ rộng xung **1000 µs, 1500 µs, 1501 µs và 2000 µs** được kiểm chứng thành công. Chênh lệch giữa hai mức 1500 µs và 1501 µs xác nhận độ phân giải **1 µs**.

Báo cáo định thời sau triển khai ghi nhận **WNS = 2,274 ns** và **WHS = 0,118 ns** cho các đường đã được ràng buộc.

Trên bo thực tế, hệ thống tiếp nhận lệnh qua UART, cập nhật tham số điều khiển qua AXI4-Lite và điều khiển servo MG996R quay khi thay đổi giá trị nhập trên Vitis Serial Terminal.

Video chạy servo: https://drive.google.com/drive/folders/1YMViQI5qMcK-UanskGR3VRqKx5Pt3nfI?usp=sharing
