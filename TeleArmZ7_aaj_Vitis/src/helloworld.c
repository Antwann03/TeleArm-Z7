/******************************************************************************
*
* Copyright (C) 2009 - 2014 Xilinx, Inc.  All rights reserved.
*
* Permission is hereby granted, free of charge, to any person obtaining a copy
* of this software and associated documentation files (the "Software"), to deal
* in the Software without restriction, including without limitation the rights
* to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
* copies of the Software, and to permit persons to whom the Software is
* furnished to do so, subject to the following conditions:
*
* The above copyright notice and this permission notice shall be included in
* all copies or substantial portions of the Software.
*
* Use of the Software is limited solely to applications:
* (a) running on a Xilinx device, or
* (b) that interact with a Xilinx device through a bus or interconnect.
*
* THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
* IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
* FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL
* XILINX  BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY,
* WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF
* OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
* SOFTWARE.
*
* Except as contained in this notice, the name of the Xilinx shall not be used
* in advertising or otherwise to promote the sale, use or other dealings in
* this Software without prior written authorization from Xilinx.
*
******************************************************************************/

/*
 * helloworld.c: simple test application
 *
 * This application configures UART 16550 to baud rate 9600.
 * PS7 UART (Zynq) is not initialized by this application, since
 * bootrom/bsp configures it to baud rate 115200
 *
 * ------------------------------------------------
 * | UART TYPE   BAUD RATE                        |
 * ------------------------------------------------
 *   uartns550   9600
 *   uartlite    Configurable only in HW design
 *   ps7_uart    115200 (configured by bootrom/bsp)
 */
#include <stdio.h>
#include "xparameters.h"
#include "xgpio.h"
#include "sleep.h"

int main(void)
{
    XGpio gpio;
    // previous readings, for change detection
    u32 pa = 0, pb = 0;

    // Setting up the AXI GPIO block (the link from the PL to the ARM)
    XGpio_Initialize(&gpio, XPAR_AXI_GPIO_0_DEVICE_ID);
    XGpio_SetDataDirection(&gpio, 1, 0xFFFFFFFF);   // channel 1: all inputs
    XGpio_SetDataDirection(&gpio, 2, 0xFFFFFFFF);   // channel 2: all inputs

    while (1) {
        // Read both 32-bit words from the PL
    	 // [11:0] base, [27:16] shoulder
        u32 a = XGpio_DiscreteRead(&gpio, 1);
        // [11:0] elbow, [27:16] wrist, [28] button
        u32 b = XGpio_DiscreteRead(&gpio, 2);
        // How much each pot moved since the last print
        int d0 = (int)(a & 0xFFF)         - (int)(pa & 0xFFF);
        int d1 = (int)((a >> 16) & 0xFFF) - (int)((pa >> 16) & 0xFFF);
        int d2 = (int)(b & 0xFFF)         - (int)(pb & 0xFFF);
        int d3 = (int)((b >> 16) & 0xFFF) - (int)((pb >> 16) & 0xFFF);

        // Did the button change?
        int bc = ((b >> 28) & 1) != ((pb >> 28) & 1);

        // Print only if a pot moved more than 20 counts, or the button changed
        if (d0 > 20 || d0 < -20 || d1 > 20 || d1 < -20 ||
            d2 > 20 || d2 < -20 || d3 > 20 || d3 < -20 || bc) {

            // & 0xFFF keeps 12 bits; >> 16 and >> 28 move the upper fields down
            printf("base=%4lu shoulder=%4lu elbow=%4lu wrist=%4lu btn=%lu\r\n",
                   a & 0xFFF, (a >> 16) & 0xFFF,
                   b & 0xFFF, (b >> 16) & 0xFFF, (b >> 28) & 1);
            pa = a;
            pb = b;
        }
        usleep(50000);
    }
    return 0;
}
