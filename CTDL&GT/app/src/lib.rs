#![no_std]

use soroban_sdk::{contract, contractimpl, contracttype, Address, Env, String, Symbol, Vec, Map, panic_with_error, log};

#[derive(Clone)]
#[contracttype]
pub enum DataKey {
    BookCount,
    Book(u32),
    BorrowRecord(u32),
    Owner,
    BookTitle(u32),
    BookAuthor(u32),
    BookIsbn(String),
    Borrower(u32),
    BorrowStatus(u32),
}

#[derive(Clone)]
#[contracttype]
pub struct Book {
    pub id: u32,
    pub title: String,
    pub author: String,
    pub isbn: String,
    pub available: bool,
    pub total_copies: u32,
    pub available_copies: u32,
}

#[derive(Clone)]
#[contracttype]
pub struct BorrowRecord {
    pub book_id: u32,
    pub borrower: Address,
    pub borrowed_at: u64,
    pub expected_return_date: u64,
    pub returned: bool,
    pub return_date: Option<u64>,
}

#[derive(Clone)]
#[contracttype]
pub struct Library {
    pub owner: Address,
    pub total_books: u32,
    pub total_copies: u32,
    pub borrowed_copies: u32,
}

#[contract]
pub struct LibraryContract;

#[contractimpl]
impl LibraryContract {
    /// Initialize the library contract with an owner
    pub fn init(env: Env, owner: Address) {
        owner.require_auth();

        if env.storage().persistent().has(&DataKey::Owner) {
            panic_with_error!(&env, Error::AlreadyInitialized);
        }

        env.storage().persistent().set(&DataKey::Owner, &owner);
        env.storage().persistent().set(&DataKey::BookCount, &0u32);

        log!(&env, "Library initialized with owner: {}", owner);
    }

    /// Add a new book to the library
    pub fn add_book(
        env: Env,
        title: String,
        author: String,
        isbn: String,
        copies: u32,
    ) -> u32 {
        let owner: Address = env
            .storage()
            .persistent()
            .get(&DataKey::Owner)
            .expect(Error::NotInitialized);
        owner.require_auth();

        if copies == 0 {
            panic_with_error!(&env, Error::InvalidCopies);
        }

        let mut book_count: u32 = env
            .storage()
            .persistent()
            .get(&DataKey::BookCount)
            .unwrap_or(0);

        book_count += 1;

        let book = Book {
            id: book_count,
            title: title.clone(),
            author: author.clone(),
            isbn: isbn.clone(),
            available: true,
            total_copies: copies,
            available_copies: copies,
        };

        env.storage()
            .persistent()
            .set(&DataKey::Book(book_count), &book);
        env.storage()
            .persistent()
            .set(&DataKey::BookCount, &book_count);
        env.storage()
            .persistent()
            .set(&DataKey::BookTitle(book_count), &title);
        env.storage()
            .persistent()
            .set(&DataKey::BookAuthor(book_count), &author);
        env.storage()
            .persistent()
            .set(&DataKey::BookIsbn(isbn), &book_count);

        log!(&env, "Book added: ID {}, Title: {}", book_count, title);

        book_count
    }

    /// Get book details by ID
    pub fn get_book(env: Env, book_id: u32) -> Book {
        env.storage()
            .persistent()
            .get(&DataKey::Book(book_id))
            .expect(Error::BookNotFound)
    }

    /// Borrow a book from the library
    pub fn borrow_book(
        env: Env,
        book_id: u32,
        borrower: Address,
        days: u64,
    ) -> u32 {
        borrower.require_auth();

        let mut book: Book = env
            .storage()
            .persistent()
            .get(&DataKey::Book(book_id))
            .expect(Error::BookNotFound);

        if book.available_copies == 0 {
            panic_with_error!(&env, Error::NoCopiersAvailable);
        }

        if days == 0 || days > 90 {
            panic_with_error!(&env, Error::InvalidBorrowDays);
        }

        let current_time = env.ledger().timestamp();
        let expected_return = current_time + (days * 86400); // 86400 seconds per day

        let mut record_id: u32 = env
            .storage()
            .persistent()
            .get(&DataKey::BorrowRecord(0))
            .unwrap_or(0);
        record_id += 1;

        let borrow_record = BorrowRecord {
            book_id,
            borrower: borrower.clone(),
            borrowed_at: current_time,
            expected_return_date: expected_return,
            returned: false,
            return_date: None,
        };

        book.available_copies -= 1;
        if book.available_copies == 0 {
            book.available = false;
        }

        env.storage()
            .persistent()
            .set(&DataKey::Book(book_id), &book);
        env.storage()
            .persistent()
            .set(&DataKey::BorrowRecord(record_id), &borrow_record);
        env.storage()
            .persistent()
            .set(&DataKey::Borrower(record_id), &borrower);

        log!(
            &env,
            "Book borrowed: Record ID {}, Book ID {}, Borrower {}",
            record_id,
            book_id,
            borrower
        );

        record_id
    }

    /// Return a borrowed book
    pub fn return_book(env: Env, record_id: u32) {
        let mut borrow_record: BorrowRecord = env
            .storage()
            .persistent()
            .get(&DataKey::BorrowRecord(record_id))
            .expect(Error::RecordNotFound);

        let returnee: Address = env
            .storage()
            .persistent()
            .get(&DataKey::Borrower(record_id))
            .expect(Error::BorrowerNotFound);

        returnee.require_auth();

        if borrow_record.returned {
            panic_with_error!(&env, Error::AlreadyReturned);
        }

        let current_time = env.ledger().timestamp();
        let mut book: Book = env
            .storage()
            .persistent()
            .get(&DataKey::Book(borrow_record.book_id))
            .expect(Error::BookNotFound);

        borrow_record.returned = true;
        borrow_record.return_date = Some(current_time);

        book.available_copies += 1;
        book.available = true;

        env.storage()
            .persistent()
            .set(&DataKey::BorrowRecord(record_id), &borrow_record);
        env.storage()
            .persistent()
            .set(&DataKey::Book(borrow_record.book_id), &book);

        let is_overdue = current_time > borrow_record.expected_return_date;

        log!(
            &env,
            "Book returned: Record ID {}, Book ID {}, Overdue: {}",
            record_id,
            borrow_record.book_id,
            is_overdue
        );
    }

    /// Remove a book from the library (owner only)
    pub fn remove_book(env: Env, book_id: u32) {
        let owner: Address = env
            .storage()
            .persistent()
            .get(&DataKey::Owner)
            .expect(Error::NotInitialized);

        owner.require_auth();

        let book: Book = env
            .storage()
            .persistent()
            .get(&DataKey::Book(book_id))
            .expect(Error::BookNotFound);

        if book.available_copies != book.total_copies {
            panic_with_error!(&env, Error::CopiesStillBorrowed);
        }

        env.storage()
            .persistent()
            .remove(&DataKey::Book(book_id));
        env.storage()
            .persistent()
            .remove(&DataKey::BookTitle(book_id));
        env.storage()
            .persistent()
            .remove(&DataKey::BookAuthor(book_id));
        env.storage()
            .persistent()
            .remove(&DataKey::BookIsbn(book.isbn));

        log!(&env, "Book removed: ID {}", book_id);
    }

    /// Get book count in the library
    pub fn get_book_count(env: Env) -> u32 {
        env.storage()
            .persistent()
            .get(&DataKey::BookCount)
            .unwrap_or(0)
    }

    /// Get library owner
    pub fn get_owner(env: Env) -> Address {
        env.storage()
            .persistent()
            .get(&DataKey::Owner)
            .expect(Error::NotInitialized)
    }

    /// Check borrow record details
    pub fn get_borrow_record(env: Env, record_id: u32) -> BorrowRecord {
        env.storage()
            .persistent()
            .get(&DataKey::BorrowRecord(record_id))
            .expect(Error::RecordNotFound)
    }

    /// Get available copies of a book
    pub fn get_available_copies(env: Env, book_id: u32) -> u32 {
        let book: Book = env
            .storage()
            .persistent()
            .get(&DataKey::Book(book_id))
            .expect(Error::BookNotFound);

        book.available_copies
    }

    /// Search book by ISBN
    pub fn search_by_isbn(env: Env, isbn: String) -> Option<u32> {
        env.storage()
            .persistent()
            .get(&DataKey::BookIsbn(isbn))
    }
}

#[derive(Clone, Copy)]
#[contracttype]
pub enum Error {
    NotInitialized = 1,
    AlreadyInitialized = 2,
    BookNotFound = 3,
    RecordNotFound = 4,
    BorrowerNotFound = 5,
    NoCopiersAvailable = 6,
    InvalidCopies = 7,
    InvalidBorrowDays = 8,
    AlreadyReturned = 9,
    CopiesStillBorrowed = 10,
}

#[cfg(test)]
mod tests {
    use super::*;
    use soroban_sdk::testutils::Address as TestAddress;

    #[test]
    fn test_init() {
        let env = Env::default();
        let owner = TestAddress::random(&env);
        
        LibraryContract::init(env.clone(), owner.clone());
        
        let stored_owner = LibraryContract::get_owner(env);
        assert_eq!(stored_owner, owner);
    }

    #[test]
    fn test_add_book() {
        let env = Env::default();
        let owner = TestAddress::random(&env);
        
        LibraryContract::init(env.clone(), owner.clone());
        
        let book_id = LibraryContract::add_book(
            env.clone(),
            String::from_slice(&env, "Rust Programming"),
            String::from_slice(&env, "Steve Klabnik"),
            String::from_slice(&env, "978-1491927281"),
            5,
        );
        
        assert_eq!(book_id, 1);
        
        let book = LibraryContract::get_book(env, book_id);
        assert_eq!(book.id, 1);
        assert_eq!(book.available_copies, 5);
    }

    #[test]
    fn test_borrow_and_return() {
        let env = Env::default();
        let owner = TestAddress::random(&env);
        let borrower = TestAddress::random(&env);
        
        LibraryContract::init(env.clone(), owner);
        
        let book_id = LibraryContract::add_book(
            env.clone(),
            String::from_slice(&env, "The Rust Book"),
            String::from_slice(&env, "Steve Klabnik"),
            String::from_slice(&env, "978-1491927281"),
            3,
        );
        
        let record_id = LibraryContract::borrow_book(
            env.clone(),
            book_id,
            borrower.clone(),
            14,
        );
        
        let available = LibraryContract::get_available_copies(env.clone(), book_id);
        assert_eq!(available, 2);
        
        LibraryContract::return_book(env.clone(), record_id);
        
        let available_after = LibraryContract::get_available_copies(env, book_id);
        assert_eq!(available_after, 3);
    }
}
