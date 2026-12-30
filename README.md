# FPGA Servo Control – Điều khiển Servo bằng FPGA và MicroBlaze

![FPGA](https://img.shields.io/badge/FPGA-Arty%20A7-blue)
![Vivado](https://img.shields.io/badge/Vivado-2022.2-orange)
![Vitis](https://img.shields.io/badge/Vitis-2022.2-green)
![Language](https://img.shields.io/badge/Language-VHDL%20%7C%20C-red)

## 1. Giới thiệu đề tài

**Tên đề tài:** Phát xung điều khiển servo 50 Hz, độ rộng 1–2 ms (độ phân giải 1 µs).

- **Học viện:** Học viện Kỹ thuật Mật mã
- **Môn học:** Thiết kế hệ thống nhúng
- **Sinh viên thực hiện:** Nguyễn Duy Khánh
- **Mã sinh viên:** DT070125
- **Lớp:** DT7A
- **Giảng viên hướng dẫn:** ThS. Nguyễn Thanh Ngọc

Đề tài thực hiện thiết kế và triển khai hệ thống điều khiển động cơ servo MG996R trên nền tảng FPGA Digilent Arty A7, sử dụng bộ xử lý mềm MicroBlaze kết hợp với IP điều khiển servo tự thiết kế bằng ngôn ngữ VHDL.

Hệ thống cho phép người dùng nhập góc quay hoặc độ rộng xung thông qua giao tiếp UART. Bộ xử lý MicroBlaze tiếp nhận, xử lý dữ liệu và ghi các tham số điều khiển vào IP thông qua giao tiếp AXI4-Lite.

---

## 2. Mục tiêu đề tài

- Thiết kế IP điều khiển servo bằng ngôn ngữ VHDL.
- Tạo tín hiệu PWM có tần số 50 Hz.
- Điều chỉnh độ rộng xung từ 1000 µs đến 2000 µs.
- Đạt độ phân giải thời gian 1 µs.
- Tích hợp IP với bộ xử lý MicroBlaze thông qua AXI4-Lite.
- Điều khiển servo thông qua giao tiếp UART.
- Mô phỏng và kiểm tra hoạt động trên phần cứng thực tế.

---

## 3. Thông số kỹ thuật

| Thông số | Giá trị |
|---|---|
| Board FPGA | Digilent Arty A7-35T |
| FPGA | Xilinx Artix-7 |
| Bộ xử lý | MicroBlaze |
| Động cơ | Servo MG996R |
| Tần số clock | 100 MHz |
| Tần số PWM | 50 Hz |
| Chu kỳ PWM | 20 ms |
| Độ rộng xung | 1000–2000 µs |
| Độ phân giải | 1 µs |
| Góc điều khiển danh định | 0°–180° |
| Giao tiếp nội bộ | AXI4-Lite |
| Giao tiếp máy tính | UART |
| Baud rate | 9600 bps |
| Điện áp tín hiệu PWM | 3.3 V |
| Điện áp cấp servo | 5 V |

---

## 4. Công cụ sử dụng

### Phần cứng

- Board FPGA Digilent Arty A7-35T.
- Động cơ Servo MG996R.
- Cáp USB kết nối máy tính.
- Adapter 12 V cấp nguồn cho board FPGA.
- Dây kết nối Jumper.

### Phần mềm

- Xilinx Vivado 2022.2.
- Xilinx Vitis 2022.2.
- Vivado Simulator (XSim).
- Vitis Serial Terminal.

### Ngôn ngữ lập trình

- **VHDL:** Thiết kế phần cứng và IP điều khiển servo.
- **C:** Lập trình điều khiển trên MicroBlaze.
- **Tcl:** Thực hiện các lệnh mô phỏng và kiểm tra thiết kế.

---

## 5. Cấu trúc thư mục

```text
FPGA-Servo-Control/
│
├── ip_repo/
│   └── servo_ip_1_0/
│       ├── hdl/
│       │   ├── servo_ip_v1_0.vhd
│       │   └── servo_ip_v1_0_S00_AXI.vhd
│       ├── src/
│       │   └── servo_core.vhd
│       └── component.xml
│
├── project_servo/          # Dự án Vivado và Block Design
├── servo_tb/               # Dự án mô phỏng Testbench
├── vitis/                  # Chương trình điều khiển MicroBlaze
│   └── servo.c
│
├── report/                 # Báo cáo đề tài
├── images/                 # Hình ảnh minh họa
├── demo/                   # Video thực nghiệm
└── README.md               # Tài liệu giới thiệu
```

---

## 6. Kiến trúc hệ thống

Hệ thống bao gồm các khối chức năng chính:

| Khối chức năng | Nhiệm vụ |
|---|---|
| MicroBlaze | Xử lý lệnh điều khiển |
| Clocking Wizard | Cung cấp clock cho hệ thống |
| Processor System Reset | Quản lý tín hiệu reset |
| AXI Interconnect | Kết nối bộ xử lý với các ngoại vi |
| AXI UART Lite | Giao tiếp nối tiếp với máy tính |
| Local Memory | Lưu trữ chương trình và dữ liệu |
| MicroBlaze Debug Module | Hỗ trợ nạp và gỡ lỗi chương trình |
| Servo IP | Tạo tín hiệu PWM điều khiển servo |

### Sơ đồ khối hệ thống

![Block Design](images/block.png)

### Luồng hoạt động

```mermaid
flowchart TD
    A[Máy tính - Vitis Serial Terminal]
    B[AXI UART Lite]
    C[MicroBlaze]
    D[AXI Interconnect]
    E[Servo IP]
    F[Servo MG996R]
    G[Clock 100 MHz]
    H[Local Memory]

    A <-->|UART| B
    B <--> D
    C <--> D
    C <--> H
    D -->|AXI4-Lite| E
    G --> E
    G --> C
    E -->|PWM 50 Hz| F
```

---

## 7. Nguyên lý hoạt động

### 7.1. Tạo xung thời gian 1 µs

Hệ thống sử dụng clock đầu vào có tần số 100 MHz.

Chu kỳ clock được tính theo công thức:

$$
T_{clk}=\frac{1}{100\times10^6}=10\,ns
$$

Số chu kỳ clock cần thiết để tạo một bước thời gian 1 µs:

$$
N=\frac{1\,\mu s}{10\,ns}=100
$$

Bộ chia tần thực hiện đếm từ 0 đến 99 để tạo tín hiệu cho phép đếm sau mỗi 1 µs.

### 7.2. Tạo tín hiệu PWM 50 Hz

Chu kỳ tín hiệu PWM:

$$
T=\frac{1}{f}=\frac{1}{50}=20\,ms
$$

Quy đổi sang microgiây:

$$
20\,ms=20000\,\mu s
$$

Bộ đếm thời gian hoạt động từ 0 đến 19999, sau đó quay trở về 0 để bắt đầu chu kỳ tiếp theo.

### 7.3. Điều chỉnh độ rộng xung

Tín hiệu đầu ra được đưa lên mức cao khi giá trị bộ đếm nhỏ hơn độ rộng xung đã thiết lập.

```vhdl
if us_cnt < pulse_reg then
    servo_out <= '1';
else
    servo_out <= '0';
end if;
```

Độ rộng xung được cập nhật tại ranh giới chu kỳ nhằm tránh làm thay đổi xung đang phát.

### 7.4. Quy đổi góc quay sang độ rộng xung

Công thức quy đổi góc danh định:

$$
Pulse=1000+\frac{Angle\times1000}{180}
$$

Công thức triển khai trong chương trình C có làm tròn:

```c
value = 1000 + (value * 1000 + 90) / 180;
```

| Góc danh định | Độ rộng xung | Duty Cycle |
|---|---|---|
| 0° | 1000 µs | 5% |
| 45° | 1250 µs | 6.25% |
| 90° | 1500 µs | 7.5% |
| 135° | 1750 µs | 8.75% |
| 180° | 2000 µs | 10% |

Góc quay thực tế phụ thuộc vào đặc tính và quá trình hiệu chuẩn của động cơ servo.

---

## 8. Thiết kế IP Servo

IP điều khiển servo được xây dựng bằng VHDL và đóng gói bằng công cụ Create and Package New IP trong Vivado.

### Các bước thiết kế

1. Tạo ngoại vi AXI4-Lite.
2. Cấu hình giao tiếp Slave với độ rộng dữ liệu 32 bit.
3. Khởi tạo 4 thanh ghi.
4. Xây dựng lõi tạo xung `servo_core.vhd`.
5. Kết nối lõi servo với các thanh ghi AXI.
6. Đóng gói IP bằng IP Packager.
7. Tích hợp IP vào Block Design.
8. Kết nối với MicroBlaze và đưa tín hiệu PWM ra ngoài FPGA.

### Bản đồ địa chỉ

| Ngoại vi | Địa chỉ cơ sở | Dung lượng |
|---|---|---|
| Local Memory | `0x00000000` | 32 KB |
| AXI UART Lite | `0x40600000` | 64 KB |
| Servo IP | `0x44A00000` | 64 KB |

### Các thanh ghi điều khiển

| Thanh ghi | Offset | Địa chỉ | Chức năng |
|---|---|---|---|
| CTRL | `0x00` | `0x44A00000` | Bật hoặc tắt bộ phát |
| PULSE_US | `0x04` | `0x44A00004` | Thiết lập độ rộng xung |
| PERIOD_US | `0x08` | `0x44A00008` | Thiết lập chu kỳ PWM |
| STATUS | `0x0C` | `0x44A0000C` | Đọc trạng thái kết thúc chu kỳ |

---

## 9. Kết nối phần cứng

### Cấu hình chân FPGA

| Tín hiệu | Chân FPGA | Chức năng |
|---|---|---|
| sys_clock | E3 | Clock 100 MHz |
| reset | C2 | Reset tích cực mức thấp |
| usb_uart_txd | D10 | Truyền dữ liệu UART |
| usb_uart_rxd | A9 | Nhận dữ liệu UART |
| servo_out | D4 | PWM tại Pmod JD1 |

### Kết nối Servo MG996R

| Dây Servo | Kết nối |
|---|---|
| Đỏ – VCC | Nguồn 5 V |
| Nâu – GND | GND chung với FPGA |
| Cam/Vàng – Signal | Pmod JD1 (D4) |

> **Lưu ý:** Nguồn cấp servo phải đáp ứng đủ dòng điện khi động cơ hoạt động. Không cấp trực tiếp điện áp 12 V vào servo hoặc chân GPIO của FPGA.

### Hình ảnh sản phẩm thực tế

![Hardware](images/laprap.png)

---

## 10. Chương trình điều khiển trên Vitis

Chương trình C chạy trên MicroBlaze thực hiện khởi tạo các thanh ghi và tiếp nhận lệnh điều khiển từ máy tính.

### Khởi tạo Servo IP

```c
#define CTRL      (SERVO + 0x00U)
#define PULSE_US  (SERVO + 0x04U)
#define PERIOD_US (SERVO + 0x08U)

Xil_Out32(CTRL, 0U);
Xil_Out32(PERIOD_US, 20000U);
Xil_Out32(PULSE_US, 1500U);
Xil_Out32(CTRL, 1U);
```

Hệ thống khởi tạo chu kỳ 20 ms và độ rộng xung 1500 µs.

### Chức năng chương trình

- Nhận dữ liệu từ UART.
- Hỗ trợ nhập góc từ 0 đến 180 độ.
- Hỗ trợ nhập trực tiếp độ rộng xung từ 1000 đến 2000 µs.
- Kiểm tra tính hợp lệ của dữ liệu.
- Ghi tham số vào thanh ghi IP.
- Phản hồi kết quả về máy tính.
- Giữ nguyên giá trị trước đó nếu nhận lệnh không hợp lệ.

---

## 11. Hướng dẫn chạy dự án

### Bước 1. Mở dự án Vivado

- Khởi động Vivado 2022.2.
- Mở file `.xpr` trong thư mục `project_servo`.
- Thêm thư mục `ip_repo` vào IP Repositories.
- Kiểm tra Block Design.
- Chạy Validate Design.

### Bước 2. Tổng hợp và triển khai

Thực hiện lần lượt:

1. Run Synthesis.
2. Run Implementation.
3. Generate Bitstream.
4. Export Hardware, chọn Include Bitstream.
5. Xuất file `.xsa`.

### Bước 3. Chạy chương trình trên Vitis

- Khởi động Vitis 2022.2.
- Tạo Platform Project từ file `.xsa`.
- Tạo Application Project sử dụng MicroBlaze.
- Thêm file `servo.c` vào thư mục `src`.
- Kiểm tra địa chỉ ngoại vi trong `xparameters.h`.
- Build Project.
- Program FPGA.
- Run Application.

### Bước 4. Kết nối Serial Terminal

| Thông số | Giá trị |
|---|---|
| Baud rate | 9600 |
| Data bits | 8 |
| Stop bits | 1 |
| Parity | None |
| Flow Control | None |

Chọn cổng COM tương ứng với board FPGA và nhập lệnh điều khiển.

### Ví dụ điều khiển

| Lệnh nhập | Kết quả |
|---|---|
| `0` | Phát xung 1000 µs |
| `45` | Phát xung 1250 µs |
| `90` | Phát xung 1500 µs |
| `135` | Phát xung 1750 µs |
| `180` | Phát xung 2000 µs |
| `1501` | Phát xung 1501 µs |
| `2001` | Báo lỗi, giữ nguyên giá trị cũ |

Nhấn Enter sau mỗi lệnh.

### Kết quả trên Vitis Serial Terminal

![UART Terminal](images/uart.png)

---

## 12. Mô phỏng và kiểm thử

### 12.1. Mô phỏng trên Vivado

Sử dụng Testbench `tb_servo_core.vhd` để kiểm tra hoạt động của bộ tạo xung.

Thời gian mô phỏng là 102 ms.

Lệnh chạy trong Tcl Console:

```tcl
restart
run 102 ms
```

### 12.2. Kết quả mô phỏng

| Chu kỳ | Độ rộng xung | Chu kỳ PWM |
|---|---|---|
| 1 | 1500 µs | 20 ms |
| 2 | 1000 µs | 20 ms |
| 3 | 1500 µs | 20 ms |
| 4 | 2000 µs | 20 ms |
| 5 | 1501 µs | 20 ms |
| 6 | 1501 µs | Chưa đủ thời gian đo |

Xung đầu tiên có độ rộng 1500 µs do giá trị khởi tạo của thanh ghi `pulse_reg`.

### 12.3. Kiểm tra độ phân giải

Hai giá trị độ rộng xung được sử dụng để kiểm tra:

- 1500 µs.
- 1501 µs.

Độ chênh lệch:

$$
\Delta t=1501-1500=1\,\mu s
$$

Kết quả mô phỏng xác nhận bộ tạo xung đáp ứng yêu cầu độ phân giải 1 µs.

### 12.4. Kiểm thử chương trình C

Chương trình được kiểm thử trên máy tính bằng cách mô phỏng các hàm nhận UART và ghi thanh ghi với 10.000 giá trị đầu vào.

| Nội dung | Kết quả |
|---|---|
| Tổng số giá trị kiểm thử | 10.000 |
| Giá trị hợp lệ | 1.182 |
| Giá trị không hợp lệ | 8.818 |

---

## 13. Kết quả đạt được

| Yêu cầu | Kết quả | Trạng thái |
|---|---|---|
| Thiết kế Servo IP | Hoàn thành | ✅ |
| Tích hợp MicroBlaze | Hoàn thành | ✅ |
| Tần số PWM | 50 Hz trên mô phỏng | ✅ |
| Chu kỳ PWM | 20 ms trên mô phỏng | ✅ |
| Độ rộng xung | 1–2 ms trên mô phỏng | ✅ |
| Độ phân giải | 1 µs trên mô phỏng | ✅ |
| Giao tiếp UART | Hoạt động | ✅ |
| Điều khiển servo thực tế | Servo quay theo lệnh | ✅ |

Hệ thống đã được triển khai thành công trên FPGA và điều khiển được động cơ servo MG996R thông qua giao tiếp UART.

Các thông số thời gian được kiểm chứng bằng mô phỏng. Thực nghiệm trên phần cứng xác nhận khả năng tiếp nhận lệnh và chuyển động của động cơ.

---

## 14. Tài liệu tham khảo

1. [Digilent – Arty FPGA Board Reference Manual](https://digilent.com/reference/_media/reference/programmable-logic/arty/arty_rm.pdf)

2. [Digilent – Arty Schematic](https://digilent.com/reference/_media/reference/programmable-logic/arty/arty_sch.pdf)

3. [AMD – MicroBlaze Processor Reference Guide](https://docs.amd.com/r/en-US/ug984-vivado-microblaze-ref/Guide-Contents)

4. [AMD – AXI UART Lite v2.0 Product Guide](https://docs.amd.com/v/u/en-US/pg142-axi-uartlite)

5. [AMD – Vivado Design Suite User Guide: Logic Simulation](https://docs.amd.com/r/2022.2-English/ug900-vivado-logic-simulation/Using-Test-Benches-and-Stimulus-Files)

---

<p align="center">
  <b>HỌC VIỆN KỸ THUẬT MẬT MÃ</b><br>
  Thiết kế hệ thống nhúng<br>
  Nguyễn Duy Khánh – DT070125
</p>
