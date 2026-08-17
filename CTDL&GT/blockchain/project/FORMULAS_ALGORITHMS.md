# 📐 SimpleChain - Công Thức & Thuật Toán

## 1. Hash Functions

### SHA-256 (Secure Hash Algorithm 256-bit)

```
Input: M (message of any length)
Output: h (256-bit hash)

Properties:
  - Deterministic: SHA256(M) = SHA256(M)
  - Non-reversible: cannot find M from h
  - Avalanche: tiny change → completely different hash
  - Collision-resistant: unlikely to find M1 ≠ M2 where SHA256(M1) = SHA256(M2)

Security: 2^256 ≈ 10^77 combinations

Implementation:
  import hashlib
  hash = hashlib.sha256(data).hexdigest()
```

### Double SHA256

```
Used in Bitcoin
  hash = SHA256(SHA256(data))

Reason: Extra layer of security
```

### RIPEMD-160

```
Output: 160-bit (20 bytes)

Used in Bitcoin for address generation:
  address = RIPEMD160(SHA256(public_key))
```

---

## 2. Merkle Tree

### Merkle Root Calculation

```
Input: [TX1, TX2, TX3, TX4]
Output: Merkle Root (256-bit hash)

Algorithm:
  Level 0 (Leaves):
    h0 = SHA256(TX1)
    h1 = SHA256(TX2)
    h2 = SHA256(TX3)
    h3 = SHA256(TX4)

  Level 1 (Combine pairs):
    h01 = SHA256(h0 + h1)
    h23 = SHA256(h2 + h3)

  Level 2 (Root):
    root = SHA256(h01 + h23)

If odd number of transactions:
  Duplicate last: [TX1, TX2, TX3, TX3]

Time complexity: O(n)
Space complexity: O(n)
```

### Merkle Proof

```
Goal: Prove TX2 is in tree without showing all transactions

Proof: [h0, h23]
Verification:
  h1_computed = SHA256(TX2)
  h01_computed = SHA256(h0 + h1_computed)
  root_computed = SHA256(h01_computed + h23)

  if root_computed == root: ✓ Valid

Time: O(log n)
Space: O(log n)
```

---

## 3. Proof of Work (PoW)

### Mining Problem

```
Find nonce N such that:
  SHA256(block_data + N) < Target

Where target depends on difficulty:
  Target = MAX_TARGET / Difficulty

  MAX_TARGET = 2^256 - 1

Difficulty vs Time:
  Higher difficulty → harder to find → longer time to mine
```

### Difficulty Adjustment (Bitcoin)

```
Goal: Keep block time constant (~10 min)

Formula:
  new_difficulty = old_difficulty × (target_time / actual_time)

Example:
  - Target: 2016 blocks × 10 min = 20,160 min
  - Actual: 18,000 min (blocks came faster)
  - new_diff = old_diff × (20,160 / 18,000)
  - new_diff = old_diff × 1.12 (12% increase)
```

### Expected Tries to Mine

```
Given:
  - Difficulty D (leading zeros required)
  - Each hash ~ uniform random 256-bit number

P(hash < target) = target / 2^256 = 1 / D

Expected attempts: D

Example:
  D = 1,000,000
  Expected attempts: 1,000,000
  Average time per hash: 10^-9 seconds
  Expected mining time: 1 second
```

### PoW Verification

```
Given: Block B, Nonce N
Verify:
  1. hash = SHA256(block_data + N)
  2. count_leading_zeros(hash) >= difficulty
  3. If true: block is valid

Time: O(1) - just one hash computation!
```

---

## 4. Digital Signature (ECDSA)

### Signing

```
Input: Message M, Private Key d
Output: Signature (r, s)

Algorithm (Simplified):
  1. Generate random k
  2. R = k × G (G = generator point)
  3. r = R.x mod n
  4. z = hash(M)
  5. s = k^-1 × (z + r×d) mod n
  6. Signature = (r, s)

Security: 256-bit private key → ~2^256 security
```

### Verification

```
Input: Message M, Signature (r, s), Public Key Q
Output: Valid/Invalid

Algorithm:
  1. w = s^-1 mod n
  2. z = hash(M)
  3. u1 = w × z mod n
  4. u2 = w × r mod n
  5. (x, y) = u1×G + u2×Q
  6. If x mod n == r: ✓ Valid

Time: Same as signing
```

### Properties

```
Non-repudiation:
  - Only person with private key can create signature
  - Signer cannot deny signing

Authenticity:
  - Signature proves message came from signer

Integrity:
  - Any change to message → signature invalid
```

---

## 5. Consensus Algorithms

### Proof of Work (PoW)

```
Pseudocode:
  function ProofOfWork(block, difficulty):
    target = calculateTarget(difficulty)
    nonce = 0

    while True:
      hash = SHA256(block + nonce)

      if hash < target:
        return nonce

      nonce += 1

  function VerifyProofOfWork(block, difficulty):
    return SHA256(block + block.nonce) < target
```

### Proof of Stake (PoS)

```
Pseudocode:
  function SelectValidator(current_validators):
    total_stake = sum(v.stake for v in validators)

    # Weighted random selection
    random_index = random(0, total_stake)

    cumulative = 0
    for validator in validators:
      cumulative += validator.stake
      if cumulative >= random_index:
        return validator

  function Finalize(block):
    # Need 2/3 signatures
    valid_signatures = 0
    for signature in block.signatures:
      if verify(signature):
        valid_signatures += 1

    if valid_signatures >= validators.length * 2/3:
      block.finalized = True
```

### Byzantine Fault Tolerance (PBFT)

```
Pseudocode:
  function PBFT(request):
    # Phase 1: Pre-prepare
    leader.broadcast(PRE_PREPARE, request)

    # Phase 2: Prepare
    for each replica:
      send(PREPARE, request)

    # Phase 3: Commit
    if received 2f+1 prepare messages:
      send(COMMIT, request)

    # Phase 4: Finalize
    if received 2f+1 commit messages:
      execute(request)

  Tolerance: Can handle f Byzantine nodes where 3f+1 ≤ N
```

---

## 6. Transaction Validation

### Check Transaction Validity

```
function IsValidTransaction(tx):
  # 1. Format check
  if not tx.hasValidFormat():
    return False

  # 2. Signature verification
  if not VerifySignature(tx.message, tx.signature, tx.sender):
    return False

  # 3. Balance check
  sender_balance = GetBalance(tx.sender)
  if sender_balance < tx.amount + tx.fee:
    return False

  # 4. Nonce check (replay protection)
  if tx.nonce != expected_nonce[tx.sender]:
    return False

  # 5. Self-transfer check
  if tx.sender == tx.receiver:
    return False

  # 6. Amount check
  if tx.amount <= 0:
    return False

  return True
```

---

## 7. Block Validation

### Check Block Validity

```
function IsValidBlock(block, previous_block):
  # 1. PoW verification
  if not VerifyProofOfWork(block.header, block.difficulty):
    return False

  # 2. Hash verification
  if SHA256(block.header) != block.hash:
    return False

  # 3. Merkle root verification
  computed_merkle = CalculateMerkleRoot(block.transactions)
  if computed_merkle != block.merkle_root:
    return False

  # 4. Link verification
  if block.previous_hash != previous_block.hash:
    return False

  # 5. Timestamp check
  if block.timestamp <= previous_block.timestamp:
    return False

  # 6. Index check
  if block.index != previous_block.index + 1:
    return False

  # 7. Transaction validation
  for tx in block.transactions:
    if not IsValidTransaction(tx):
      return False

  return True
```

---

## 8. Chain Validation

### Check Entire Blockchain

```
function IsValidChain(chain):
  for i from 1 to size(chain):
    current = chain[i]
    previous = chain[i-1]

    if not IsValidBlock(current, previous):
      return False

  return True
```

---

## 9. State Management

### Update Account State

```
function UpdateState(block):
  total_fees = 0

  for tx in block.transactions:
    if tx.sender != "SYSTEM":
      accounts[tx.sender].balance -= tx.amount
      total_fees += tx.fee

    accounts[tx.receiver].balance += tx.amount

  # Miner reward
  miner = block.miner_address
  accounts[miner].balance += MINING_REWARD + total_fees
```

### Rollback State

```
function RollbackState(block):
  for tx in block.transactions:
    if tx.sender != "SYSTEM":
      accounts[tx.sender].balance += tx.amount + tx.fee_portion

    accounts[tx.receiver].balance -= tx.amount

  # Remove miner reward
  miner = block.miner_address
  accounts[miner].balance -= (MINING_REWARD + total_fees)
```

---

## 10. Network Propagation

### Transaction Broadcasting

```
function BroadcastTransaction(tx, known_peers):
  for peer in all_peers:
    if peer not in known_peers:
      peer.AddTransactionToMempool(tx)

      # Exponential backoff retransmit
      if peer.not_ack_after_timeout:
        BroadcastTransaction(tx, known_peers + [peer])
```

### Block Propagation

```
function BroadcastBlock(block, known_peers):
  for peer in all_peers:
    if peer not in known_peers:
      peer.AddBlock(block)  # Validate + add

      if peer.accepted:
        # Relay to its peers
        peer.Broadcast(block, known_peers)
```

---

## 11. Difficulty Adjustment

### Bitcoin-style Adjustment

```
function AdjustDifficulty():
  # Every 2016 blocks
  if current_block.index % 2016 == 0:

    # Calculate time taken for last 2016 blocks
    time_passed = current_block.timestamp -
                  chain[current_block.index - 2016].timestamp

    # Target: 2 weeks (in seconds)
    target_time = 2 * 7 * 24 * 60 * 60  # 1,209,600 seconds

    # Calculate new difficulty
    new_difficulty = old_difficulty * target_time / time_passed

    # Cap to prevent extreme jumps
    if new_difficulty > old_difficulty * 4:
      new_difficulty = old_difficulty * 4
    elif new_difficulty < old_difficulty / 4:
      new_difficulty = old_difficulty / 4

    return new_difficulty
```

---

## 12. Time Complexity Analysis

### Operations

| Operation      | Time   | Space | Notes          |
| -------------- | ------ | ----- | -------------- |
| SHA256 hash    | O(1)   | O(1)  | Constant data  |
| Merkle root    | O(n)   | O(n)  | n transactions |
| PoW verify     | O(1)   | O(1)  | One hash       |
| PoW mine       | O(d)   | O(1)  | d avg attempts |
| Sig verify     | O(1)   | O(1)  | ECDSA          |
| Block validate | O(n)   | O(1)  | n transactions |
| Chain validate | O(m·n) | O(1)  | m blocks, n tx |
| Tx broadcast   | O(p)   | O(1)  | p peers        |

---

## 13. Security Assumptions

### Required

```
1. Collision-resistant hashing
   - Impossible to find M1 ≠ M2 with SHA256(M1) = SHA256(M2)

2. Non-reversible hashing
   - Cannot compute input from SHA256 output

3. Difficult PoW problem
   - Finding nonce requires exponential work on average

4. ECDSA security
   - Cannot derive private key from public key or signatures

5. Network assumptions
   - Messages eventually delivered (permissionless)
   - <50% nodes are Byzantine (PoW) or <33% (BFT)
```

### Threat Model

```
Attacker capabilities:
  - Control network (see all messages)
  - Spend computing power
  - Spend money
  - Create fake identities

Attacker goals:
  - Reverse transaction
  - Double-spend coins
  - Censor transactions

Defense:
  - 51% attack hard (majority hash power needed)
  - Chain confirmation (deeper = more secure)
  - Majority consensus
```

---

## 14. Formulas Summary

```
Hash Function:
  hash = SHA256(message)

Merkle Root:
  merkle_root = SHA256(SHA256(TX1) hash + SHA256(TX2) hash)

Proof of Work:
  SHA256(block_data + nonce) < Target
  Target = 2^256 / Difficulty

Digital Signature (ECDSA):
  signature = (r, s)
  r = (k·G).x mod n
  s = k^-1·(hash(M) + r·d) mod n

Block Reward:
  Total Reward = Mining Reward + Sum(Transaction Fees)

Expected Blocks:
  blocks_per_hour = 60 / block_time_minutes

Attack Cost (51%):
  cost >= 50% of total hardware investment + operating costs

Transaction Confirmation:
  Confidence = 1 - (1/2^(confirmations))
  (Each confirmation halves attack probability)
```

---

## 📚 Further References

- NIST SHA-256 Specification
- SEC2: Recommended Elliptic Curve Domain Parameters
- Bitcoin Difficulty Adjustment Algorithm
- Ethereum EIP Standards

---

**Master these formulas → Master blockchain! 🧮**
