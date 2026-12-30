/* MicroBlaze + AXI UART Lite. FPGA tao xung; C chi dat thong so.
 * Kiem tra BASEADDR trong xparameters.h va offset trong S00_AXI.vhd. */
#include "xparameters.h"
#include "xil_io.h"
#include "xil_printf.h"
#include "xuartlite_l.h"

#ifdef XPAR_SERVO_IP_0_S00_AXI_BASEADDR
#define SERVO XPAR_SERVO_IP_0_S00_AXI_BASEADDR
#else
#define SERVO XPAR_SERVO_IP_0_BASEADDR
#endif
#ifdef XPAR_AXI_UARTLITE_0_BASEADDR
#define UART_ADDR XPAR_AXI_UARTLITE_0_BASEADDR
#else
#define UART_ADDR XPAR_UARTLITE_0_BASEADDR
#endif

#define CTRL      (SERVO + 0x00U)
#define PULSE_US  (SERVO + 0x04U)
#define PERIOD_US (SERVO + 0x08U)

int main(void)
{
    int value = 0, digits = 0, invalid = 0;
    Xil_Out32(CTRL, 0U);          /* Tat trong khi cau hinh */
    Xil_Out32(PERIOD_US, 20000U); /* 20 ms = 50 Hz */
    Xil_Out32(PULSE_US, 1500U);   /* Vi tri giua */
    Xil_Out32(CTRL, 1U);          /* Bat phat xung */

    xil_printf("Nhap goc 0-180 hoac do rong 1000-2000 us, nhan Enter.\r\n");
    while (1) {
        u8 ch = XUartLite_RecvByte(UART_ADDR);
        if (ch == '\r' || ch == '\n') {
            if (digits == 0 && !invalid) continue; /* Bo qua dong trong */
            /* Quy doi goc danh dinh sang us, lam tron den 1 us. */
            if (value <= 180)
                value = 1000 + (value * 1000 + 90) / 180;
            if (!invalid && value >= 1000 && value <= 2000) {
                Xil_Out32(PULSE_US, (u32)value);
                xil_printf("Da dat: %d us\r\n", value);
            } else {
                xil_printf("Lenh sai. Giu gia tri cu.\r\n");
            }
            value = digits = invalid = 0;
        } else if (ch >= '0' && ch <= '9' && digits < 4) {
            value = value * 10 + (ch - '0');
            digits++;
        } else {
            invalid = 1; /* Khong chap nhan ky tu la hay qua 4 chu so */
        }
    }
}
