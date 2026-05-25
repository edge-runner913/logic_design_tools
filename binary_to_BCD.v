`timescale 1ns / 1ps

module binary_to_BCD (
	input clk, rst_n,
	input [23:0] binary_in,
	input start,
	output reg [3:0] d0, 
	output reg [3:0] d1, 
	output reg [3:0] d2, 
	output reg [3:0] d3, 
	output reg [3:0] d4, 
	output reg [3:0] d5, 
	output reg [3:0] d6,
	output reg ready
);
	reg state;       
	reg [23:0] shift_reg;
	reg [4:0] count;

	wire [3:0] next_d0 = (d0 >= 5) ? (d0 + 4'd3) : d0;
    wire [3:0] next_d1 = (d1 >= 5) ? (d1 + 4'd3) : d1;
    wire [3:0] next_d2 = (d2 >= 5) ? (d2 + 4'd3) : d2;
    wire [3:0] next_d3 = (d3 >= 5) ? (d3 + 4'd3) : d3;
    wire [3:0] next_d4 = (d4 >= 5) ? (d4 + 4'd3) : d4;
    wire [3:0] next_d5 = (d5 >= 5) ? (d5 + 4'd3) : d5;
    wire [3:0] next_d6 = (d6 >= 5) ? (d6 + 4'd3) : d6;
	always @(posedge clk, negedge rst_n) begin
		if (!rst_n) begin
			d0 <= 4'd0;
			d1 <= 4'd0;
			d2 <= 4'd0;
			d3 <= 4'd0;
			d4 <= 4'd0;
			d5 <= 4'd0;
			d6 <= 4'd0;
			shift_reg <= 24'd0;
			state <= 0;
			count <= 5'd0;
			ready <= 1'b1;
		end else if (state == 0) begin
			if (start) begin            // 收到開始訊號！
				shift_reg <= binary_in; // 把要轉換的 24-bit 分數吃進來
				count <= 5'd0;          // 計數器歸零，準備數 24 次
				{d6, d5, d4, d3, d2, d1, d0} <= 28'd0; // BCD 顯示區清空
				state <= 1;
				ready <= 1'b0; 		// 舉起牌子告訴大家「轉換中」
			end
		end else if (state == 1) begin
			if (count == 5'd24) begin // 24 個 bit 都推完了！
				ready <= 1'b1;        // 舉起牌子告訴大家「轉換完成」
				state <= 0;        // 回到等待狀態
			end else begin
				ready <= 1'b0;
				count <= count + 5'd1; // 計數器 +1
				
				// 【大風吹拼接法】
				// 把自己加3處理後的 [2:0] (也就是左移)，加上右邊那位數的最高位 [3]
				d6 <= { next_d6[2:0], next_d5[3] };
				d5 <= { next_d5[2:0], next_d4[3] };
				d4 <= { next_d4[2:0], next_d3[3] };
				d3 <= { next_d3[2:0], next_d2[3] };
				d2 <= { next_d2[2:0], next_d1[3] };
				d1 <= { next_d1[2:0], next_d0[3] };
				d0 <= { next_d0[2:0], shift_reg[23] };

				shift_reg <= shift_reg << 1;
			end
		end
	end
endmodule
