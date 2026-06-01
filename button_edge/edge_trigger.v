module edge_trigger (
	input signal_in,
	input neg,
	input clk,
	input rst_n,
	output signal_out
);
	// 用來儲存上一個時鐘週期的狀態，then 常開只會偵測一次
	reg prev; 
	always @(posedge clk, negedge rst_n) begin
        if (!rst_n) begin
            prev <= 0;
        end else begin
            prev <= signal_in;
        end
    end
	assign signal_out = (signal_in == 1 ^ neg) && (prev == 0 ^ neg);
endmodule