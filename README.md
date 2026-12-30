Điều khiển servo MG996R bằng FPGA Arty và MicroBlaze
Đề tài · Phát xung điều khiển servo 50 Hz, độ rộng 1–2 ms (độ phân giải 1 µs)
Học phần · Thiết kế hệ thống nhúng — Học viện Kỹ thuật Mật mã
Sinh viên · Nguyễn Duy Khánh

Nhập 90 hoặc 1500 trên Vitis Serial Terminal để đặt độ rộng xung 1500 µs. Nhập tiếp 1501 để tăng độ rộng thêm 1 µs mà vẫn giữ chu kỳ 20 ms. MicroBlaze nhận lệnh qua UART, còn IP viết bằng VHDL duy trì chuỗi xung ngay cả khi máy tính ngừng gửi dữ liệu.
Nguyên lý hoạt động
Từ clock 100 MHz, bộ chia tạo tín hiệu cho phép đếm sau mỗi 100 nhịp, tương ứng 1 µs. Bộ đếm khung chạy từ 0 đến 19.999. Đầu ra ở mức cao khi giá trị đếm nhỏ hơn độ rộng đã chốt.

Khi có lệnh mới, MicroBlaze ghi độ rộng vào thanh ghi qua AXI4-Lite. Lõi servo_core chốt giá trị mới ở cuối khung để không làm thay đổi xung đang phát. Xung đầu tiên sau khi bật IP có độ rộng 1500 µs.
Chạy trên phần cứng
1. Kết nối
Thiết kế sử dụng bo Digilent Arty với FPGA Artix-7 35T, servo MG996R và kết nối USB-UART.
Dây servo	Kết nối
Tín hiệu, vàng hoặc cam	Pmod JD1, chân FPGA D4, mức logic 3,3 V
Nguồn, đỏ	Nguồn 5 V ổn định, đủ dòng cho servo khi khởi động
GND, nâu hoặc đen	GND nguồn servo nối chung với GND của bo
Lưu ý nguồn cấp
Ngắt nguồn trước khi đấu dây. Kiểm tra cực tính theo nhãn của servo. Không nối dây nguồn servo trực tiếp vào adapter 12 V, chân VIN hoặc chân tín hiệu FPGA. Khi dùng nguồn 5 V riêng, chỉ nối chung GND và đưa tín hiệu JD1 đến servo.

2. Cấu hình Vivado
1. Mở dự án trong project_servo/ bằng Vivado 2022.2. Nếu Vivado chưa nhận diện IP, thêm ip_repo/ vào danh sách IP Repositories.
2. Mở Block Design và kiểm tra kết nối giữa MicroBlaze, AXI Interconnect, AXI UART Lite và servo_ip_0. Clock cấp cho IP phải là 100 MHz.
3. Đối chiếu chân trong XDC và địa chỉ trong Address Editor với các bảng bên dưới. Chạy Validate Design.
4. Tạo HDL wrapper nếu dự án chưa có, chạy Generate Bitstream rồi xuất phần cứng dạng XSA có kèm bitstream.
3. Nạp ứng dụng Vitis
1. Tạo hoặc cập nhật platform từ XSA. Chọn bộ xử lý MicroBlaze và hệ điều hành standalone.
2. Thêm mã điều khiển C vào thư mục src của ứng dụng. Chỉ giữ một hàm main(). Kiểm tra địa chỉ trong xparameters.h và chọn AXI UART Lite làm đầu ra chuẩn.
3. Biên dịch, cấu hình FPGA rồi chạy ứng dụng trên MicroBlaze.
4. Kết nối Vitis Serial Terminal với cổng COM của bo ở 9600 baud, 8N1. Gửi mỗi lệnh trên một dòng và nhấn Enter.
Lệnh điều khiển
Nhập	Độ rộng đặt	Ý nghĩa
0 hoặc 1000	1000 µs	Đầu dưới của dải
45	1250 µs	Góc danh định 45°
90 hoặc 1500	1500 µs	Giữa dải
1501	1501 µs	Tăng 1 µs so với giữa dải
180 hoặc 2000	2000 µs	Đầu trên của dải
181, 999, 2001, 12a	Giữ nguyên	Lệnh không hợp lệ
Chương trình nhận tối đa bốn chữ số. Giá trị từ 0 đến 180 được quy đổi theo công thức C dưới đây. Giá trị từ 1000 đến 2000 được dùng trực tiếp theo đơn vị microgiây.
pulse_us = 1000 + (angle * 1000 + 90) / 180;
Góc là giá trị quy ước của phần mềm. Terminal hiển thị độ rộng đã yêu cầu. Mô hình không có cảm biến trả về góc thực của trục.
Kiểm thử và kết quả
Trong dự án servo_tb/, chọn tb_servo_core làm đỉnh mô phỏng, mở Run Behavioral Simulation rồi chạy trong Tcl Console.
restart
run 102 ms
Theo dõi servo_out và đối chiếu độ rộng xung với thông báo trong Tcl Console. Đo chu kỳ giữa hai sườn lên liên tiếp và độ rộng từ sườn lên đến sườn xuống của cùng xung.
Phép thử	Kết quả
Mô phỏng lõi trên XSim	Sáu xung lần lượt rộng 1500, 1000, 1500, 2000, 1501 và 1501 µs. Cả năm chu kỳ đo được đều dài 20 ms.
Độ phân giải	Xung thứ năm dài hơn xung thứ ba 1 µs.
Kiểm thử mã C trên máy tính	Trong 10.000 dòng số từ 0 đến 9999, chương trình chấp nhận 1.182 dòng và từ chối 8.818 dòng khi dùng hàm mô phỏng UART và ghi thanh ghi.
Thử trên bo	Terminal trả về giá trị đặt và trục servo quay khi thay đổi lệnh.
Độ phân giải 1 µs đã được kiểm tra trong mô phỏng. Thử nghiệm trên bo xác nhận chuyển động của servo. Chưa có phép đo độ rộng xung trực tiếp tại JD1 bằng máy hiện sóng.
Thông số tích hợp
<details>
<summary>Chân FPGA, địa chỉ AXI và các thanh ghi servo</summary>Cổng	Chân FPGA	Chức năng
sys_clock	E3	Clock 100 MHz
reset	C2	Reset tích cực mức thấp
usb_uart_rxd	A9	Nhận dữ liệu từ máy tính
usb_uart_txd	D10	Gửi phản hồi về máy tính
servo_out	D4	PWM tại JD1
Địa chỉ cơ sở của AXI UART Lite là 0x40600000. IP servo dùng địa chỉ cơ sở 0x44A00000 trong thiết kế này.
Thanh ghi	Địa chỉ	Chức năng
CTRL	0x44A00000	Bit 0 bật hoặc tắt bộ phát
PULSE_US	0x44A00004	Độ rộng xung, bit 15–0
PERIOD_US	0x44A00008	Chu kỳ, đặt bằng 20000 µs
STATUS	0x44A0000C	Bit 0 phản ánh tín hiệu done trong một nhịp clock
</details>Tài liệu tham khảo
- Digilent – Arty FPGA Board Reference Manual
- Digilent – Arty Schematic
- AMD – MicroBlaze Processor Reference Guide
- AMD – AXI UART Lite Product Guide
- AMD – Vivado Logic Simulation
