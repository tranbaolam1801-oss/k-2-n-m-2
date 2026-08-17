# 🔒 Bảo Mật & Đồng Thuận SimpleChain

## 1. Mã Hóa & Hash

### 1.1 SHA-256 (Secure Hash Algorithm)

```
Đặc điểm:
  - Output: 256 bits (32 bytes)
  - Deterministic: f(x) = f(x) luôn
  - Collision-resistant: khó tìm X ≠ Y mà f(X) = f(Y)
  - Pre-image resistant: không thể reverse hash

Ứng dụng:
  - Hash block
  - Hash transaction
  - Merkle root calculation

Ví dụ:
  SHA256("hello") = 2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824
  SHA256("hello ") = 7f83b1657ff1fc53b92dc18148a1d65dfc2d4b1fa3d677284addd200126d9069
  (1 ký tự khác → hoàn toàn khác)
```

### 1.2 ECDSA (Elliptic Curve Digital Signature Algorithm)

```
Cặp khóa:
  Private Key (256 bits): Secret, chỉ owner biết
  Public Key (512 bits): Public, cộng đồng biết

Signing:
  Input: Message, Private Key
  Algorithm: ECDSA secp256k1
  Output: Signature (r, s) = 512 bits

Verification:
  Input: Message, Signature, Public Key
  Output: Valid/Invalid

Ứng dụng:
  - Chứng minh owner transaction
  - Chống forged transaction
  - Non-repudiation (không thể phủ nhận)
```

### 1.3 Example ECDSA

```
Alice:
  Private Key: abc123... (KEEP SECRET)
  Public Key: 0x123456... (PUBLIC)

Alice muốn gửi tin:
  Message: "Transfer 10 coins to Bob"

  Sign:
    Signature = ECDSA_Sign(Message, Private_Key)
    Result: (r=abc..., s=def...)

  Broadcast: Message + Signature

Bất kỳ ai xác minh:
  ECDSA_Verify(Message, Signature, Alice_Public_Key)
  → Only valid if Alice signed!
  → Không ai khác có private key → không fake được
```

## 2. Proof of Work (PoW)

### 2.1 PoW Mechanism

```
Problem: Tìm nonce N sao cho:
  SHA256(BlockData + N) < Target

Target phụ thuộc Difficulty:
  Difficulty = 1: Target rất lớn, dễ tìm
  Difficulty = 1000000: Target rất nhỏ, khó tìm

Mining:
  Yêu cầu: Tính toán nhiều lần
  Chi phí: Năng lượng điện, thời gian tính toán
  Lợi ích: Reward nếu mine thành công

Thách thức 51% Attack:
  - Attacker cần >50% tổng hash power
  - Rất tốn kém!
  - Mạng càng lớn → càng khó tấn công
```

### 2.2 Difficulty Adjustment

```
Mục tiêu: Block time ≈ constant (e.g., 10 phút)

Công thức điều chỉnh:
  New_Difficulty = Old_Diff × (Target_Time / Actual_Time)

Ví dụ Bitcoin:
  - Điều chỉnh mỗi 2016 blocks (~2 tuần)
  - Target time: 10 min/block × 2016 = 20160 min

  Nếu actual time = 18000 min (nhanh hơn):
    New_Diff = Old_Diff × (20160 / 18000) = 1.12 × Old_Diff
    ↑ Tăng độ khó

  Nếu actual time = 25000 min (chậm hơn):
    New_Diff = Old_Diff × (20160 / 25000) = 0.81 × Old_Diff
    ↓ Giảm độ khó
```

### 2.3 PoW Pseudocode

```
def mine_block(block, target_difficulty):
    # target_difficulty = số leading zeros

    nonce = 0
    max_nonce = 2^32 - 1

    while nonce <= max_nonce:
        # Serialize block with current nonce
        block_data = block.serialize()
        hash_value = SHA256(block_data + nonce)

        # Check if hash meets difficulty
        if count_leading_zeros(hash_value) >= target_difficulty:
            return nonce  # Found!

        nonce += 1

    return None  # Not found (very rare)


def verify_work(block, difficulty):
    block_data = block.serialize()
    hash_value = SHA256(block_data + block.nonce)

    leading_zeros = count_leading_zeros(hash_value)
    return leading_zeros >= difficulty
```

## 3. Blockchain Security

### 3.1 Chain Validation

```
Khi nhận block mới, validate:

1. Syntax Validation:
   ✓ Block format hợp lệ
   ✓ Nonce là số nguyên
   ✓ Timestamp hợp lệ

2. Proof of Work:
   ✓ SHA256(block) < target
   ✓ Leading zeros >= difficulty
   ✓ nonce không dùng lại

3. Chain Link:
   ✓ previous_hash == hash of previous block
   ✓ Không có gap trong chain
   ✓ timestamp > previous timestamp

4. Transaction Validation:
   Cho mỗi transaction:
   ✓ Signature hợp lệ
   ✓ Sender có đủ balance
   ✓ Fee ≥ minimum fee
   ✓ Không double-spend
   ✓ Nonce tăng (Account model)

5. State Validation:
   ✓ State root nếu có
   ✓ Account state consistent
```

### 3.2 Attack Vectors

```
51% Attack (Coalition Attack):
  - Attacker kiểm soát >50% hash rate
  - Có thể:
    ✗ Rewrite history (reorg)
    ✗ Double-spend coin
    ✗ Censor transaction
  - Không thể:
    ✓ Steal coin từ address khác (need private key)
    ✓ Change past block (need redo PoW from start)
    ✓ Infinite coin (block reward fixed)

  Phòng chống:
    - Phân tán miner (mining pool)
    - Increase network hash rate
    - Monitor hash rate distribution

Double-Spend Attack:
  Trình tự:
    1. Tạo TX1: Alice → Bob: 100 coins
    2. Broadcast TX1
    3. Gửi TX2 conflicting: Alice → Charlie: 100 coins
    4. Nếu TX2 được confirm trước → Bob không nhận được!

  Phòng chống:
    - Broadcast first (mempool protection)
    - Confirmation depth (6 blocks = ~60 min)
    - Lower fee = slower (less priority)

Sybil Attack:
  - Attacker tạo nhiều fake node
  - Cố gắng isolate một node từ network

  Phòng chống:
    - PoW cost (tạo fake node tốn resources)
    - Reputation: Node history
    - Bootstrap node diversity

Eclipse Attack:
  - Attacker kiểm soát tất cả peer connections
  - Victim chỉ nhận info từ attacker

  Phòng chống:
    - Diverse peer selection
    - Permanent connections (outbound)
    - Longer history download

Selfish Mining:
  - Miner mine privately không broadcast
  - Nếu network mine block, release private → fork
  - Có thể gain advantage

  Phòng chống:
    - Game theory (không profitable)
    - Block propagation speed
    - Consensus protocol design
```

### 3.3 Transaction Malleability

```
Vấn đề:
  - ECDSA signature có 2 valid forms (r, s) và (r, -s)
  - Attacker có thể change signature format
  - TX hash thay đổi (nhưng vẫn valid!)
  - Gây confusion (double-spend illusion)

Ví dụ:
  TX1: A → B: 1 coin
  TX_ID_1 = SHA256(A, B, 1, signed_data_1)

  Attacker modify:
  TX1': A → B: 1 coin (signature changed)
  TX_ID_1' = SHA256(A, B, 1, signed_data_1') ≠ TX_ID_1

  Confuse: Là 2 TX khác nhau hay cùng 1 TX?

Phòng chống:
  - Canonical signature form (BIP66, BIP62)
  - SegWit (Segregated Witness)
  - Transaction ID excludes signature
```

## 4. So Sánh Cơ Chế Đồng Thuận

### 4.1 Proof of Stake (PoS)

```
Nguyên tắc:
  - Validator stake (lock-up) coin
  - Càng many stake → càng likely được chọn
  - Nếu validate sai → lose stake (slashing)

Ưu điểm:
  ✓ Energy efficient (không mining)
  ✓ Faster finality
  ✓ Prevent 51% (wealth attack expensive)
  ✓ Scalable

Nhược điểm:
  ✗ Rich gets richer (wealth concentration)
  ✗ Nothing-at-stake problem
  ✗ Require chain history (weak subjectivity)
```

### 4.2 Delegated PoS (DPoS)

```
Nguyên tắc:
  - Token holder vote cho delegates
  - Delegates validate block
  - Efficient: Fewer validators

Ưu điểm:
  ✓ Democratic participation
  ✓ Energy efficient
  ✓ Faster than PoW
  ✓ Governance involved

Nhược điểm:
  ✗ More centralized (fewer validators)
  ✗ Voter apathy
  ✗ Cartel risk
```

### 4.3 Byzantine Fault Tolerance (PBFT)

```
Nguyên tắc:
  - N validators reach consensus
  - Tolerate f faulty validators where f < N/3
  - Multi-round voting

Ưu điểm:
  ✓ Instant finality
  ✓ No mining needed
  ✓ Very secure

Nhược điểm:
  ✗ O(N²) message complexity
  ✗ Limited scalability
  ✗ Centralized

So sánh:

┌────────────┬────────────┬────────────┬────────────┐
│   Metric   │    PoW     │    PoS     │   PBFT     │
├────────────┼────────────┼────────────┼────────────┤
│ Energy     │    HIGH    │    LOW     │   MEDIUM   │
│ Finality   │   SLOW     │   FAST     │   INSTANT  │
│ Scalability│    LOW     │  MEDIUM    │    LOW     │
│ Centralization│  LOW    │  MEDIUM    │   HIGH     │
│ Complexity │   SIMPLE   │   MEDIUM   │    HIGH    │
│ Real-world │  Bitcoin   │  Ethereum2 │ Hyperledger│
└────────────┴────────────┴────────────┴────────────┘
```

## 5. Cryptographic Primitives

### 5.1 Hash Functions

```
SHA-256:
  Input: any length
  Output: 256 bits (32 bytes)

  Properties:
    - Deterministic
    - Avalanche: 1 bit change → 50% bits change
    - Fast computation
    - Collision resistant
    - Pre-image resistant

  Usage: Block hash, TX hash, Merkle root

RIPEMD-160:
  Input: any length
  Output: 160 bits (20 bytes)

  Usage: Address generation (Bitcoin)
  Formula: Address = RIPEMD160(SHA256(public_key))
```

### 5.2 Key Derivation

```
HD (Hierarchical Deterministic) Wallets:

Master Seed → Master Private Key
    ↓
Derivation Path: m/44'/0'/0'/0/0 (BIP44)
    ↓
Child Private Key
    ↓
Child Public Key
    ↓
Address

Advantage:
  - Single seed generates infinite keys
  - Hierarchical structure
  - Backup & restore easy (1 seed)
```

## 6. Network Security

### 6.1 Message Authentication

```
Challenge:
  - Verify node is really who claims to be
  - Prevent replay attacks
  - Prevent man-in-the-middle

Solution:
  - Message digest: HMAC(message, secret)
  - Timestamp validation
  - Nonce (number used once)
  - Challenge-response protocol
```

### 6.2 P2P Connection Security

```
Handshake:
  1. Both nodes exchange public keys
  2. Derive shared secret (ECDH)
  3. Establish encrypted channel
  4. Authenticate credentials
  5. Exchange node info

Encrypted communication:
  - AES-256-GCM for encryption
  - HMAC for authentication
  - PFS (Perfect Forward Secrecy)
```

## 7. Smart Contract Security (Simplified)

### 7.1 Common Vulnerabilities

```
1. Re-entrancy:
   Function A calls untrusted external
   → External calls back Function A
   → State not updated yet
   → Logic error

   Fix: ERC reentrancy guard, check-effect-interact pattern

2. Overflow/Underflow:
   uint8 x = 255;
   x++;  // x = 0 (overflow!)

   Fix: Use SafeMath library, uint256 instead

3. Timestamp Dependency:
   Block time not guaranteed strictly consecutive

   Fix: Use block.number instead of timestamp

4. Delegatecall Vulnerability:
   delegatecall can change caller's storage!

   Fix: Careful proxy pattern usage

5. Front-Running:
   Attacker sees pending TX in mempool
   → Send higher fee TX first
   → Get advantage

   Fix: Commit-reveal scheme, encryption
```

### 7.2 Audit Checklist

```
[ ] Input validation (require checks)
[ ] Access control (onlyOwner, roles)
[ ] Math operations (SafeMath, overflow)
[ ] Re-entrancy protection
[ ] Integer precision (fixed point)
[ ] Timestamp usage appropriate
[ ] Gas limit attack prevention
[ ] Exception handling (revert, assert)
[ ] Event logging
[ ] Upgrade mechanism (if any)
```

---

**Last Updated**: March 2026
