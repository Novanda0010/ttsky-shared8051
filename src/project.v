`default_nettype none

// TODO: Ganti nama modul sesuai username GitHub sebelum push ke Tiny Tapeout,
// contoh: tt_um_<github_user>_shared8051 (dan sesuaikan info.yaml: top_module).
module tt_um_novanda0010_shared8051 (
    input  wire [7:0] ui_in,    // host_wdata[7:0]
    output wire [7:0] uo_out,   // multiplexed debug / host_rdata output
    input  wire [7:0] uio_in,   // [6:0] host_addr, [7] host_we
    output wire [7:0] uio_out,  // tied low (all uio used as inputs)
    output wire [7:0] uio_oe,   // 8'b0000_0000 (input mode, no contention)
    input  wire       ena,      // core run enable
    input  wire       clk,      // 50 MHz system clock
    input  wire       rst_n     // active-low reset
);

    wire        rst      = ~rst_n;
    wire        host_we  = uio_in[7] & ena;
    wire [6:0]  host_addr = uio_in[6:0];
    wire [7:0]  host_wdata = ui_in;

    wire [7:0]  host_rdata;
    wire [7:0]  dbg_a;
    wire [7:0]  dbg_b;
    wire [15:0] dbg_pc;
    wire [7:0]  dbg_psw;
    wire        done;
    wire        fault;
    wire        retire;

    // Debug output selector: tulis ui_in[2:0] ke host_addr 7'h7F dengan host_we=1
    reg [2:0] dbg_sel;
    always @(posedge clk) begin
        if (rst) begin
            dbg_sel <= 3'b000;
        end else if (host_we && (host_addr == 7'h7F)) begin
            dbg_sel <= host_wdata[2:0];
        end
    end

    // Core instance
    shared8051 u_core (
        .clk        (clk),
        .rst        (rst),
        .run        (ena),
        .host_we    (host_we && (host_addr != 7'h7F)),
        .host_addr  (host_addr),
        .host_wdata (host_wdata),
        .host_rdata (host_rdata),
        .dbg_a      (dbg_a),
        .dbg_b      (dbg_b),
        .dbg_pc     (dbg_pc),
        .dbg_psw    (dbg_psw),
        .done       (done),
        .fault      (fault),
        .retire     (retire)
    );

    reg [7:0] uo_mux;
    always @(*) begin
        case (dbg_sel)
            3'b000: uo_mux = dbg_a;
            3'b001: uo_mux = dbg_b;
            3'b010: uo_mux = dbg_pc[7:0];
            3'b011: uo_mux = dbg_pc[15:8];
            3'b100: uo_mux = dbg_psw;
            3'b101: uo_mux = host_rdata;
            3'b110: uo_mux = {5'b00000, retire, fault, done};
            default: uo_mux = dbg_a;
        endcase
    end

    assign uo_out  = uo_mux;
    assign uio_out = 8'b0000_0000;
    assign uio_oe  = 8'b0000_0000;

endmodule
