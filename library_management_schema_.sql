
-- Final Project: Library Management System (MySQL 5.6+ compatible)
-- All DATE columns fixed to DATETIME to allow DEFAULT CURRENT_TIMESTAMP

-- Drop existing database if any
DROP DATABASE IF EXISTS library_db;

-- 1) Create database
CREATE DATABASE library_db
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_general_ci;
USE library_db;

-- 2) Tables

CREATE TABLE members (
  member_id       BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  first_name      VARCHAR(100)    NOT NULL,
  last_name       VARCHAR(100)    NOT NULL,
  email           VARCHAR(255)    NOT NULL,
  phone           VARCHAR(30),
  address_line1   VARCHAR(255),
  address_line2   VARCHAR(255),
  city            VARCHAR(120),
  join_date       DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  status          ENUM('ACTIVE','INACTIVE') NOT NULL DEFAULT 'ACTIVE',
  PRIMARY KEY (member_id),
  UNIQUE KEY uq_members_email (email),
  UNIQUE KEY uq_members_phone (phone)
) ENGINE=InnoDB;

CREATE TABLE member_cards (
  member_id   BIGINT UNSIGNED NOT NULL,
  card_number VARCHAR(50)     NOT NULL,
  issued_on   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (member_id),
  UNIQUE KEY uq_card_number (card_number),
  CONSTRAINT fk_member_cards_member
    FOREIGN KEY (member_id) REFERENCES members(member_id)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE staff (
  staff_id    BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  full_name   VARCHAR(150)    NOT NULL,
  email       VARCHAR(255)    NOT NULL,
  role        ENUM('LIBRARIAN','ASSISTANT','ADMIN') NOT NULL DEFAULT 'LIBRARIAN',
  hire_date   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (staff_id),
  UNIQUE KEY uq_staff_email (email)
) ENGINE=InnoDB;

CREATE TABLE publishers (
  publisher_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name         VARCHAR(255)    NOT NULL,
  PRIMARY KEY (publisher_id),
  UNIQUE KEY uq_publishers_name (name)
) ENGINE=InnoDB;

CREATE TABLE authors (
  author_id   BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  first_name  VARCHAR(100)    NOT NULL,
  last_name   VARCHAR(100)    NOT NULL,
  PRIMARY KEY (author_id)
) ENGINE=InnoDB;

CREATE TABLE books (
  book_id        BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  isbn13         CHAR(13)        NOT NULL,
  title          VARCHAR(255)    NOT NULL,
  publisher_id   BIGINT UNSIGNED,
  published_year YEAR,
  edition        VARCHAR(50),
  language_code  VARCHAR(10),
  total_pages    INT UNSIGNED,
  PRIMARY KEY (book_id),
  UNIQUE KEY uq_books_isbn13 (isbn13),
  KEY idx_books_publisher (publisher_id),
  CONSTRAINT fk_books_publisher
    FOREIGN KEY (publisher_id) REFERENCES publishers(publisher_id)
    ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE book_authors (
  book_id    BIGINT UNSIGNED NOT NULL,
  author_id  BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (book_id, author_id),
  KEY idx_ba_author (author_id),
  CONSTRAINT fk_ba_book
    FOREIGN KEY (book_id) REFERENCES books(book_id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_ba_author
    FOREIGN KEY (author_id) REFERENCES authors(author_id)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE categories (
  category_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name        VARCHAR(120)    NOT NULL,
  PRIMARY KEY (category_id),
  UNIQUE KEY uq_categories_name (name)
) ENGINE=InnoDB;

CREATE TABLE book_categories (
  book_id     BIGINT UNSIGNED NOT NULL,
  category_id BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (book_id, category_id),
  KEY idx_bc_category (category_id),
  CONSTRAINT fk_bc_book
    FOREIGN KEY (book_id) REFERENCES books(book_id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_bc_category
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE copies (
  copy_id        BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  book_id        BIGINT UNSIGNED NOT NULL,
  barcode        VARCHAR(64)     NOT NULL,
  shelf_location VARCHAR(50),
  status         ENUM('AVAILABLE','LOANED','RESERVED','LOST','DAMAGED') NOT NULL DEFAULT 'AVAILABLE',
  PRIMARY KEY (copy_id),
  UNIQUE KEY uq_copies_barcode (barcode),
  KEY idx_copies_book (book_id),
  CONSTRAINT fk_copies_book
    FOREIGN KEY (book_id) REFERENCES books(book_id)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE loans (
  loan_id     BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  copy_id     BIGINT UNSIGNED NOT NULL,
  member_id   BIGINT UNSIGNED NOT NULL,
  staff_id    BIGINT UNSIGNED,
  loan_date   DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
  due_date    DATETIME         NOT NULL,
  return_date DATETIME         NULL,
  PRIMARY KEY (loan_id),
  KEY idx_loans_member (member_id),
  KEY idx_loans_copy (copy_id),
  KEY idx_loans_staff (staff_id),
  CONSTRAINT fk_loans_copy
    FOREIGN KEY (copy_id) REFERENCES copies(copy_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_loans_member
    FOREIGN KEY (member_id) REFERENCES members(member_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_loans_staff
    FOREIGN KEY (staff_id) REFERENCES staff(staff_id)
    ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE reservations (
  reservation_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  book_id        BIGINT UNSIGNED NOT NULL,
  member_id      BIGINT UNSIGNED NOT NULL,
  copy_id        BIGINT UNSIGNED NULL,
  reserved_at    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  status         ENUM('PENDING','FULFILLED','CANCELLED') NOT NULL DEFAULT 'PENDING',
  PRIMARY KEY (reservation_id),
  KEY idx_res_book (book_id),
  KEY idx_res_member (member_id),
  KEY idx_res_copy (copy_id),
  CONSTRAINT fk_res_book
    FOREIGN KEY (book_id) REFERENCES books(book_id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_res_member
    FOREIGN KEY (member_id) REFERENCES members(member_id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_res_copy
    FOREIGN KEY (copy_id) REFERENCES copies(copy_id)
    ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE copy_status_audit (
  audit_id   BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  copy_id    BIGINT UNSIGNED NOT NULL,
  old_status ENUM('AVAILABLE','LOANED','RESERVED','LOST','DAMAGED') NOT NULL,
  new_status ENUM('AVAILABLE','LOANED','RESERVED','LOST','DAMAGED') NOT NULL,
  changed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (audit_id),
  KEY idx_audit_copy (copy_id),
  CONSTRAINT fk_audit_copy
    FOREIGN KEY (copy_id) REFERENCES copies(copy_id)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;
