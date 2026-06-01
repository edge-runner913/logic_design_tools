module HalfHz (
	input clk,
    input rst_n,
    output reg out
);
	wire signal_out;
	M100 m100_inst (
		.clk(clk),
		.rst_n(rst_n),
		.signal_out(signal_out)
	);

	always @(posedge clk, negedge rst_n) begin
		if (!rst_n) begin
			out <= 0;
		end else if (signal_out == 1'b1) begin
			out <= ~out; // 當收到 M100 傳來的 clock ，翻轉輸出
		end // 如果 signal_out 是 0，out 就會自動保持原狀態，不需要特別處理
	end
endmodule