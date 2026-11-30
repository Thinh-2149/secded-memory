# SECDED Memory

[Interactive demo](https://thinh-2149.github.io/secded-memory/) · [Verification runs](../../actions)

Sixteen addresses hold extended Hamming codewords with eight payload bits and five parity bits. A read repairs a single data error in the returned value and reports double-bit errors. Fault injection flips the addressed stored bits. A corrected read does not rewrite the stored codeword. The design uses synchronous active-high reset on the rising clock edge.

## Block diagram

```mermaid
flowchart LR
  A["Byte input"]
  B["Hamming encoder"]
  C["16-word memory"]
  D["Syndrome and decoder"]
  A --> B --> C --> D
```

## Signal interface

| Signal | Direction | Behavior |
| --- | --- | --- |
| address, write_data | Input | Word address and byte |
| write_enable, read_enable | Input | Write or read command |
| inject_enable, flip_mask | Input | XOR mask applied to stored codeword |
| read_data, valid, corrected, double_error, syndrome | Output | Readback and error classification |

## Verification

All 256 byte values, all 13 one-bit positions and all 78 two-bit combinations per byte, plus an uninitialized read.

The live demo uses an interactive browser model. Its recorded testbench sample table uses the Icarus Verilog VCD. GitHub Actions retains the full VCD, sample JSON, and Yosys synthesis log.

## Reproduce locally

With Icarus Verilog, Yosys and Node.js installed, run the following from this directory.

```sh
iverilog -g2012 -s test -o simulation rtl.sv test.sv
vvp simulation
yosys -p 'read_verilog -sv rtl.sv; synth -top circuit; check -assert; stat'
node build.cjs
```

Open `dist/index.html` to see the demo with recorded RTL samples. The checked-in `index.html` also opens offline.
