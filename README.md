# Two-Process Speculative Decoding Demo

Run two real GGUF models on one computer. A draft worker proposes token IDs, and a target worker verifies them, writes the accepted output, and provides the token that advances generation. The workers exchange proposals and decisions through files in `shared/`.

## Run the demo

Use Linux or WSL with Bash, Git, CMake, a C++ compiler, and Python 3 with `venv`. Run all commands from the root of this demo repository.

Build the two workers from the [llama.cpp split example](https://github.com/Doffin-azure/llama-split-speculative.cpp/tree/c62f321b266b17bfd85b0080a02593f19f5380a7/examples/spec-split-verify):

```bash
git clone --branch feat/split-spec-timing-record \
  https://github.com/Doffin-azure/llama-split-speculative.cpp.git ../llama.cpp
cmake -S ../llama.cpp -B ../llama.cpp/build -DCMAKE_BUILD_TYPE=Release \
  -DLLAMA_BUILD_TESTS=OFF -DLLAMA_BUILD_TOOLS=OFF \
  -DLLAMA_BUILD_SERVER=OFF -DLLAMA_OPENSSL=OFF
cmake --build ../llama.cpp/build --parallel 4 \
  --target llama-spec-split-draft llama-spec-split-verify
```

Use tokenizer-compatible GGUFs. The example uses Llama 3.2 Instruct 1B as the draft model and 3B as the target, both quantized to Q4_K_M. Replace the two model paths with your own:

```bash
DRAFT_MODEL=/path/to/Llama-3.2-1B-Instruct-Q4_K_M.gguf \
VERIFY_MODEL=/path/to/Llama-3.2-3B-Instruct-Q4_K_M.gguf \
PROMPT='For large language models, speculative decoding speeds up token generation by' \
MAX_OUTPUT_TOKENS=64 \
bash run_model_demo_native_full.sh
```

The launcher returns after starting both workers. Watch the verification rounds until the log reports `target stream fully emitted`, then press Ctrl+C to exit `tail`:

```bash
tail -f shared/verify_native.log
```

```bash
cat shared/document.md
python3 -c 'import json; s = json.load(open("shared/state.json")); print("done:", s["done"], "committed tokens:", s["accepted_pos"])'
bash clean_demo.sh
```

Each verifier log line reports how many tokens the draft proposed and how many the target accepted. `shared/decision.json` contains the latest verification decision.

### Recorded run

WSL, Llama 3.2 Instruct 1B and 3B Q4_K_M, using the command above:

```text
[verify-native][timing] round=21 draft=4 accept=4 reject=0 comm=124.039ms decode=118.204ms sample=0.580ms rollback=0.002ms
[verify-native][timing] round=22 draft=4 accept=0 reject=1 comm=105.613ms decode=122.777ms sample=0.177ms rollback=0.024ms
[verify-native] target stream fully emitted
done: True committed tokens: 64
```

## Android companion demo

The [Android–Windows project](https://github.com/Doffin-azure/Android-Speculative-Inference#android-app-screenshot) runs drafting on the phone and verification on the PC. This screenshot shows the prompt and output from a separate run on an Android phone.

<img src="https://raw.githubusercontent.com/Doffin-azure/Android-Speculative-Inference/main/docs/media/android-speculative-demo.png" alt="Android app showing a speculative decoding prompt and its generated output" width="380">

For desktop experiment records, see the [experiment index](EXPERIMENT_INDEX.md).
