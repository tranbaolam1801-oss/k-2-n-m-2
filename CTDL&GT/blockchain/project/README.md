# SimpleChain - Hệ Thống Blockchain Giáo Dục

## Giới thiệu

**SimpleChain** là một blockchain toàn chức năng được thiết kế cho mục đích giáo dục và nghiên cứu. Cung cấp việc hiểu biết sâu về cách các blockchain hoạt động.

## 📋 Mục Đích Hệ Thống

### Ứng dụng chính:

- **Smart Contracts**: Cho phép lưu trữ dữ liệu và thực thi logic tùy ý
- **Lưu trữ dữ liệu phi tập trung**: Đảm bảo tính bất biến của dữ liệu
- **Hệ thống ghi chép**: Supply chain, chứng chỉ số, lịch sử giao dịch

### Đối tượng người dùng:

- Sinh viên học về công nghệ blockchain
- Lập trình viên muốn hiểu rõ cơ chế blockchain
- Nhà nghiên cứu về hệ thống phân tán

## 🏗️ Cấu Trúc Dự Án

```
project/
├── docs/
│   ├── DESIGN.md              # Thiết kế chi tiết
│   ├── ARCHITECTURE.md        # Kiến trúc tổng thể
│   └── SECURITY.md            # Bảo mật và cơ chế đồng thuận
├── src/
│   ├── __init__.py
│   ├── block.py               # Cấu trúc Block
│   ├── transaction.py         # Cấu trúc Transaction
│   ├── blockchain.py          # Blockchain chính
│   ├── node.py                # Node trong mạng
│   ├── consensus.py           # Cơ chế đồng thuận (PoW)
│   ├── crypto.py              # Kiến trúc mã hóa
│   └── network.py             # Giao tiếp P2P
├── examples/
│   ├── basic_demo.py          # Demo cơ bản
│   ├── smart_contract.py      # Ví dụ Smart Contract
│   └── network_demo.py        # Demo mạng đa node
├── tests/
│   ├── test_block.py
│   ├── test_transaction.py
│   └── test_blockchain.py
├── README.md                  # File này
└── requirements.txt           # Dependencies
```

## 🚀 Quick Start

### Cài đặt:

```bash
cd project
pip install -r requirements.txt
```

### Chạy demo cơ bản:

```bash
python examples/basic_demo.py
```

### Chạy demo mạng:

```bash
python examples/network_demo.py
```

## 📖 Tài Liệu Chi Tiết

Xem các file tài liệu:

- [DESIGN.md](./docs/DESIGN.md) - Thiết kế blockchain
- [ARCHITECTURE.md](./docs/ARCHITECTURE.md) - Kiến trúc hệ thống
- [SECURITY.md](./docs/SECURITY.md) - Bảo mật và đồng thuận

## 🔑 Các Thành Phần Chính

### 1. **Block**

- Header: hash, timestamp, nonce, merkle root
- Body: danh sách transaction
- Linked list: mỗi block chứa hash của block trước

### 2. **Transaction**

- Sender, Receiver, Amount
- Chữ ký số (Digital Signature)
- Timestamp

### 3. **Blockchain**

- Chuỗi các block liên kết
- Validation logic
- State management

### 4. **Consensus Mechanism**

- Proof of Work (PoW)
- Mining process
- Difficulty adjustment

### 5. **Node**

- Lưu trữ blockchain
- Xác thực transaction
- Gửi và nhận block
- Mining

### 6. **Network**

- P2P communication
- Transaction broadcast
- Block propagation

## 🔒 Bảo Mật

- **SHA-256** cho hashing
- **ECDSA** cho digital signature
- **Merkle Tree** cho transaction verification
- **Proof of Work** cho consensus
- Chống tấn công: 51% attack, double spending

## 📈 Mở Rộng

- Layer 2 Solutions
- Sharding
- Rollups
- Tích hợp API gateway

## 📝 Licence

Giáo dục - Sử dụng tự do

---

**Tác giả**: AI Blockchain Expert  
**Ngày**: 2026
