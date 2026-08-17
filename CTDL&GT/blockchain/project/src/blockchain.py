"""
Mô-đun Blockchain chính
Quản lý chain, validation, state management
"""

from typing import List, Dict, Optional
from block import Block, GenesisBlock, BlockHeader
from transaction import Transaction, TransactionPool
from crypto import CryptoUtil


class Account:
    """Một tài khoản với balance
    
    Attributes:
        address: Địa chỉ tài khoản
        balance: Số lượng tiền hiện tại
        nonce: Số thứ tự (chống replay attack)
    """
    
    def __init__(self, address: str, balance: float = 0):
        self.address = address
        self.balance = balance
        self.nonce = 0
    
    def __repr__(self) -> str:
        return f"Account({self.address[:12]}: {self.balance:.2f})"


class Blockchain:
    """Blockchain chính - Quản lý chain, transactions, accounts
    
    Attributes:
        chain: Danh sách blocks
        difficulty: Độ khó mining current
        accounts: State của các accounts (address -> Account)
        transaction_pool: Mempool của pending transactions
        mining_reward: Phần thưởng cho miner khi mine block
    """
    
    def __init__(self, difficulty: int = 2, mining_reward: float = 10.0):
        """Khởi tạo blockchain
        
        Args:
            difficulty: Độ khó mining (số leading zeros cần)
            mining_reward: Tiền thưởng khi mine block thành công
        """
        self.chain: List[Block] = []
        self.difficulty = difficulty
        self.mining_reward = mining_reward
        self.accounts: Dict[str, Account] = {}
        self.transaction_pool = TransactionPool()
        
        # Tạo genesis block
        self._create_genesis_block()
    
    def _create_genesis_block(self) -> None:
        """Tạo genesis block (block đầu tiên)"""
        genesis = GenesisBlock()
        self.chain.append(genesis)
        print(f"✨ Genesis block created: {genesis.hash[:16]}...")
    
    def get_latest_block(self) -> Block:
        """Lấy block mới nhất của chain"""
        return self.chain[-1]
    
    def get_chain_height(self) -> int:
        """Chiều cao của blockchain (số blocks)"""
        return len(self.chain)
    
    def is_chain_valid(self) -> bool:
        """Kiểm tra xem toàn bộ chain có hợp lệ không
        
        Returns:
            True nếu chain hợp lệ
        """
        for i in range(1, len(self.chain)):
            current_block = self.chain[i]
            previous_block = self.chain[i - 1]
            
            # Verify block
            if not current_block.verify(previous_block):
                print(f"❌ Chain invalid at block {i}")
                return False
        
        return True
    
    def add_block(self, block: Block) -> bool:
        """Thêm block vào chain (sau khi mine)
        
        Args:
            block: Block cần thêm
            
        Returns:
            True nếu thêm thành công
        """
        previous_block = self.get_latest_block()
        
        # Verify block
        if not block.verify(previous_block):
            print(f"❌ Block verification failed!")
            return False
        
        # Add block vào chain
        self.chain.append(block)
        
        # Update state (process transactions)
        self._process_block_transactions(block)
        
        return True
    
    def mine_block(self, miner_address: str) -> Optional[Block]:
        """Mine một block mới (PoW)
        
        Args:
            miner_address: Địa chỉ của miner (nhận reward)
            
        Returns:
            Block được mine, hoặc None nếu lỗi
        """
        # Lấy pending transactions từ pool
        pending_txs = self.transaction_pool.get_transactions(count=10)
        
        # Tạo coinbase transaction (reward cho miner)
        coinbase_tx = Transaction(
            sender="SYSTEM",
            receiver=miner_address,
            amount=self.mining_reward,
            fee=0
        )
        coinbase_tx.tx_id = coinbase_tx.calculate_hash()
        
        # Tạo block mới
        latest_block = self.get_latest_block()
        block = Block(
            index=len(self.chain),
            header=BlockHeader(
                previous_hash=latest_block.hash,
                difficulty=self.difficulty
            ),
            transactions=[coinbase_tx] + pending_txs
        )
        
        # Mine block (find valid nonce via PoW)
        print(f"\n🔨 Miner {miner_address[:8]}... bắt đầu mining...")
        block.mine()
        
        # Add block to chain
        if self.add_block(block):
            # Remove mined transactions từ pool
            tx_ids = [tx.tx_id for tx in pending_txs]
            self.transaction_pool.remove_transactions(tx_ids)
            
            print(f"✅ Block #{block.index} mined! "
                  f"{miner_address[:8]}... earned {self.mining_reward} coins")
            return block
        else:
            print("Failed to add mined block to chain")
            return None
    
    def submit_transaction(self, tx: Transaction) -> bool:
        """Submit transaction vào mempool
        
        Args:
            tx: Transaction
            
        Returns:
            True nếu thêm vào pool thành công
        """
        # Validate transaction
        if not self._validate_transaction(tx):
            print(f"❌ Transaction validation failed: {tx}")
            return False
        
        # Add to transaction pool
        success = self.transaction_pool.add_transaction(tx, validate=True)
        
        if success:
            print(f"✅ TX added to pool: {tx}")
        
        return success
    
    def _validate_transaction(self, tx: Transaction) -> bool:
        """Validate transaction trước khi thêm vào pool
        
        Args:
            tx: Transaction
            
        Returns:
            True nếu hợp lệ
        """
        # Check basic validation
        if tx.sender == tx.receiver:
            print("Error: Sender = Receiver")
            return False
        
        if tx.amount <= 0:
            print("Error: Amount <= 0")
            return False
        
        if tx.fee < 0:
            print("Error: Fee < 0")
            return False
        
        # Check balance (trừ SYSTEM transactions)
        if tx.sender != "SYSTEM":
            account = self.get_account(tx.sender)
            total_required = tx.amount + tx.fee
            
            if account.balance < total_required:
                print(f"Error: Insufficient balance. "
                      f"Have {account.balance}, need {total_required}")
                return False
        
        return True
    
    def _process_block_transactions(self, block: Block) -> None:
        """Xử lý transactions trong block (update state)
        
        Args:
            block: Block với transactions
        """
        for tx in block.transactions:
            self._apply_transaction(tx)
    
    def _apply_transaction(self, tx: Transaction) -> None:
        """Apply transaction vào account state
        
        Args:
            tx: Transaction
        """
        if tx.sender != "SYSTEM":
            sender_account = self.get_account(tx.sender)
            sender_account.balance -= (tx.amount + tx.fee)
        
        receiver_account = self.get_account(tx.receiver)
        receiver_account.balance += tx.amount
    
    def get_account(self, address: str) -> Account:
        """Lấy account hoặc tạo mới nếu không tồn tại
        
        Args:
            address: Địa chỉ tài khoản
            
        Returns:
            Account object
        """
        if address not in self.accounts:
            self.accounts[address] = Account(address, balance=0)
        
        return self.accounts[address]
    
    def get_balance(self, address: str) -> float:
        """Lấy balance của một tài khoản
        
        Args:
            address: Địa chỉ tài khoản
            
        Returns:
            Balance
        """
        return self.get_account(address).balance
    
    def get_chain_info(self) -> dict:
        """Lấy thông tin về chain
        
        Returns:
            Dictionary với mọi thông tin
        """
        total_tx = sum(
            block.get_transaction_count()
            for block in self.chain
        )
        
        return {
            'height': len(self.chain),
            'difficulty': self.difficulty,
            'total_transactions': total_tx,
            'accounts': len(self.accounts),
            'pending_transactions': self.transaction_pool.size(),
            'latest_block_hash': self.get_latest_block().hash,
        }
    
    def get_chain_dict(self) -> list:
        """Trả về chain dưới dạng list of dicts (để serialize)"""
        return [block.to_dict() for block in self.chain]
    
    def to_dict(self) -> dict:
        """Chuyển toàn bộ blockchain thành dictionary"""
        return {
            'chain': self.get_chain_dict(),
            'accounts': {
                addr: account.balance
                for addr,account in self.accounts.items()
            },
            'difficulty': self.difficulty,
            'height': len(self.chain),
        }


# Test
if __name__ == "__main__":
    print("=== Testing Blockchain ===\n")
    
    # Test 1: Create blockchain
    print("1. Create Blockchain:")
    bc = Blockchain(difficulty=2, mining_reward=10.0)
    print(f"   Chain info: {bc.get_chain_info()}")
    print()
    
    # Test 2: Create accounts
    print("2. Create Accounts:")
    alice = "0xAlice"
    bob = "0xBob"
    charlie = "0xCharlie"
    
    # Tạo initial balance
    bc.get_account(alice).balance = 100
    bc.get_account(bob).balance = 50
    bc.get_account(charlie).balance = 30
    
    bc.print_accounts()
    print()
    
    # Test 3: Submit transactions
    print("3. Submit Transactions:")
    tx1 = Transaction(alice, bob, 10, 0.1)
    tx2 = Transaction(bob, charlie, 5, 0.05)
    
    bc.submit_transaction(tx1)
    bc.submit_transaction(tx2)
    
    bc.print_mempool()
    print()
    
    # Test 4: Mine block
    print("4. Mine Block 1:")
    miner1 = "0xMiner1"
    bc.mine_block(miner1)
    
    bc.print_chain()
    print()
    
    # Test 5: Check balances after mining
    print("5. Balances After Mining:")
    bc.print_accounts()
    print()
    
    # Test 6: More transactions
    print("6. More Transactions:")
    tx3 = Transaction(alice, bob, 20, 0.2)
    tx4 = Transaction(charlie, alice, 10, 0.1)
    tx5 = Transaction(bob, miner1, 15, 0.15)
    
    bc.submit_transaction(tx3)
    bc.submit_transaction(tx4)
    bc.submit_transaction(tx5)
    
    print()
    
    # Test 7: Mine block 2
    print("7. Mine Block 2:")
    miner2 = "0xMiner2"
    bc.mine_block(miner2)
    
    print()
    
    # Test 8: Final state
    print("8. Final State:")
    bc.print_accounts()
    
    print()
    print("9. Chain Validation:")
    is_valid = bc.is_valid_chain()
    print(f"   Chain valid: {is_valid}")
    
    print()
    print("10. Chain Info:")
    info = bc.get_chain_info()
    for key, value in info.items():
        print(f"   {key}: {value}")
