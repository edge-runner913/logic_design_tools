`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/05/19 21:12:53
// Design Name: 
// Module Name: sprite_renderer
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module sprite_renderer (
    input [9:0] h_cnt, v_cnt,     // VGA 目前掃描座標
    input [9:0] target_x, target_y, // 圖片左上角目標座標 [x, y]
    input [3:0] img_id,           // 要顯示第幾張圖 (0~10)
    output reg is_inside,         // 告訴 Top 模組：「我現在踩在圖片範圍內！」
    output reg [13:0] rom_addr     // 算好的 ROM 實體地址 (16張 * 128像素 = 2048, 需 11-bit)
);
    wire [9:0] local_x = h_cnt - target_x;
    wire [9:0] local_y = v_cnt - target_y;

    always @(*) begin
        // 邊界改成 32x32
        if (local_x < 10'd32 && local_y < 10'd32) begin
            is_inside = 1'b1;
            
            // 新公式：(img_id * 1024) + (local_y * 32) + local_x
            // 1024 等於左移 10 位，32 等於左移 5 位，直接用拼接 {} 代替乘法
            rom_addr = (img_id * 14'd1024) + {local_y[4:0], local_x[4:0]};
        end else begin
            is_inside = 1'b0;
            rom_addr  = 14'd0;
        end
    end

endmodule