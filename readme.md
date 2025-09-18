# Library Management System Schema

## Overview
This repository contains the **Library Management System** database schema created for the final project. It is designed as a relational database using MySQL and demonstrates proper database design with tables, constraints, and relationships.

## Features
- **Tables:** members, member_cards, staff, publishers, authors, books, copies, loans, reservations, categories, book_authors, book_categories, copy_status_audit.
- **Constraints:** Primary Keys, Foreign Keys, Unique Keys, NOT NULL constraints.
- **Relationships:**
  - One-to-One: members ↔ member_cards
  - One-to-Many: books → copies, members → loans
  - Many-to-Many: books ↔ authors, books ↔ categories

## Usage
1. Open MySQL Workbench (or CLI) and connect to your server.
2. Execute the SQL script:

```sql
SOURCE library_management_schema_.sql;
