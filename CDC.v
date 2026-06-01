`timescale 1ns / 1ps
// MARK: CDC
// Clock Domain Crossing: 將 100MHz 的短脈衝穩定轉移到 25MHz
module CDC (
	input clk,
	input clk_target,
	input rst_n,
	input in, // 100MHz 的按鍵有效脈衝
	output out // 25MHz 的按鍵有效脈衝
);
	wire key_valid_100 = in;
	wire key_valid;
	assign out = key_valid;

	reg key_valid_toggle;
	always @(posedge clk or negedge rst_n) begin
		if (!rst_n) key_valid_toggle <= 1'b0;
		else if (key_valid_100) key_valid_toggle <= ~key_valid_toggle;
	end

	reg key_valid_d1, key_valid_d2, key_valid_d3;
	always @(posedge clk_target or negedge rst_n) begin
		if (!rst_n) begin
			key_valid_d1 <= 1'b0;
			key_valid_d2 <= 1'b0;
			key_valid_d3 <= 1'b0;
		end else begin
			key_valid_d1 <= key_valid_toggle;
			key_valid_d2 <= key_valid_d1;
			key_valid_d3 <= key_valid_d2;
		end
	end
	// 當 25MHz 取樣到 toggle 發生反轉時，就產生一個 cycle 的 25MHz valid 脈衝
	assign key_valid = (key_valid_d2 ^ key_valid_d3);
endmodule
