# JPC Library Management System

This is a comprehensive, full-stack Java web application designed to manage a library's inventory, users, and book circulation. Built completely from scratch using pure Java Servlets, JSP, and standard JDBC, it implements strong security mechanisms and robust database transaction controls without relying on heavy frameworks like Spring or Hibernate.

---

## 🏗️ 1. Architecture & Technology Stack

### Technology Stack
*   **Backend:** Java 11+, Java Servlets, JSP (JavaServer Pages)
*   **Database:** MySQL 8.0
*   **Database Connectivity:** JDBC (`mysql-connector-j`)
*   **Web Server:** Apache Tomcat 9
*   **Frontend:** HTML5, CSS3 (Custom styling via internal/external stylesheets)
*   **Security:** SHA-256 (Password Hashing), Secure Random Tokens, Custom SMTP implementation

### Design Pattern: Model-View-Controller (MVC)
The project heavily relies on the MVC architecture to separate concerns:
1.  **Model (`com.jpc.model` & `com.jpc.dao`):** Represents the data structures (POJOs) and the Data Access Objects that interface directly with the MySQL database.
2.  **View (`src/main/webapp/*.jsp`):** The user interface. JSP pages dynamically render HTML based on request attributes provided by the servlets.
3.  **Controller (`com.jpc.servlet`):** The Servlets that intercept HTTP requests, process business logic, interact with the DAOs, and forward the user to the correct View.

---

## 📁 2. Detailed Project Structure

### Models (`com.jpc.model`)
These are plain Java objects (POJOs) that map directly to the database tables.
*   **`User.java`**: Represents a system user. Includes properties for authentication (email, password hash), verification status, and timestamps.
*   **`Book.java`**: Represents an inventory item. Tracks metadata (ISBN, Title, Author) and availability metrics (`totalCopies`, `availableCopies`).
*   **`Transaction.java`**: Represents a physical loan. Connects a `User` to a `Book` and tracks the lifecycle (`borrowed_at`, `due_at`, `returned_at`, `status`, and `fine_amount`).

### Data Access Objects (`com.jpc.dao`)
These classes encapsulate all raw SQL and JDBC logic.
*   **`UserDAO.java`**: Handles user creation, email lookups, and account verification updates.
*   **`BookDAO.java`**: Manages the catalog. Includes soft-deletion logic (`active = 0`) instead of hard deleting, ensuring historical transactions remain intact.
*   **`TransactionDAO.java`**: The most complex DAO. It handles the borrowing and returning mechanics. *Key detail: It implements row-level locking (`SELECT ... FOR UPDATE`) and manual transaction control (`connection.setAutoCommit(false)`) to guarantee ACID compliance and prevent two users from checking out the final copy of a book at the exact same millisecond.*

### Controllers / Servlets (`com.jpc.servlet`)
*   **`SignupServlet.java` / `LoginServlet.java`**: Handles unauthenticated access, processes user inputs, validates them, and controls the session generation.
*   **`AuthenticatedServlet.java`**: An abstract base servlet. Other servlets extend this to inherit common authentication checks and JSON response utilities.
*   **`VerifyServlet.java`**: Receives token parameters from email links and activates the user account.
*   **`DashboardServlet.java`**: Aggregates data (total books, active loans) to display on the main dashboard.
*   **`AddBookServlet.java`, `IssueBookServlet.java`, `ReturnBookServlet.java`**: Specialized controllers that execute the core library workflows.

### Utilities (`com.jpc.util`)
*   **`DBConnection.java`**: Manages the JDBC connection pool using configurations loaded from properties.
*   **`AppConfig.java`**: A robust configuration loader that checks System Properties, then Environment Variables, and finally falls back to `application.properties`.
*   **`PasswordUtil.java`**: Uses `MessageDigest` to securely hash user passwords with `SHA-256`.
*   **`TokenUtil.java`**: Generates cryptographically secure, URL-safe random tokens for email verification.
*   **`ValidationUtil.java`**: Centralized input sanitization (normalizing emails, enforcing password strength rules) to prevent bad data from reaching the database.
*   **`EmailUtil.java`**: A highly custom implementation. Instead of using the bulky `javax.mail` library, this utility communicates directly with SMTP servers (like Gmail) over raw TCP sockets using Java's `SSLSocketFactory`, passing `EHLO`, `AUTH LOGIN`, and base64 encoded payloads manually!

### Views (`src/main/webapp`)
*   **`login.jsp` & `signup.jsp`**: Unauthenticated entry points featuring responsive forms and error feedback.
*   **`dashboard.jsp`**: A personalized hub showing the user their current metrics and recent activities.
*   **`books.jsp`**: The primary operational screen. Allows users to view the catalog, add new books, and issue/return existing ones via form submissions.
*   **`WEB-INF/web.xml`**: The deployment descriptor configuring session timeouts and welcome files.

---

## 🔒 3. Core Workflows & Logic

### 1. User Registration & Authentication Flow
1.  A user submits their details via `signup.jsp`.
2.  `ValidationUtil` checks for missing fields or malformed emails.
3.  `UserDAO` checks if the email is already registered.
4.  `PasswordUtil` hashes the password.
5.  `SignupServlet` saves the user with `verified = false` (or `true` if `mail.enabled` is disabled for debugging).
6.  `TokenUtil` generates a token, and `EmailUtil` sends a verification link via raw SMTP.
7.  The user clicks the link, hitting `VerifyServlet`, which updates the database to `verified = true`.
8.  The user logs in via `LoginServlet`. A secure session is created (`request.getSession(true)`), and their `userId` is stored in the session attributes.

### 2. Circulation Logic (Issuing a Book)
Issuing a book is a highly sensitive operation. It uses strict database transactions to ensure consistency:
1.  `IssueBookServlet` receives the `bookId` and `userId`.
2.  It delegates to `TransactionDAO.issueBook()`.
3.  The DAO turns off auto-commit (`connection.setAutoCommit(false)`).
4.  It locks the specific book row using `SELECT ... FOR UPDATE` so no other thread can modify it.
5.  It checks `available_copies > 0`. If false, it rolls back the transaction.
6.  If true, it decrements `available_copies` by 1.
7.  It inserts a new record into the `transactions` table with status `BORROWED`.
8.  Finally, it calls `connection.commit()` to persist all changes safely.

---

## ⚙️ 4. Configuration & Deployment

### Application Properties
All sensitive data is managed in `src/main/resources/application.properties` (which is compiled into `WEB-INF/classes/application.properties`).

```properties
# Database Connectivity
db.url=jdbc:mysql://localhost:3306/library_db?useSSL=false&serverTimezone=UTC
db.username=root
db.password=root
db.driver=com.mysql.cj.jdbc.Driver

# SMTP / Email Settings
mail.enabled=true
mail.host=smtp.gmail.com
mail.port=587
mail.starttls=true
mail.username=your_email@gmail.com
mail.password=your_16_char_app_password
mail.from=your_email@gmail.com
mail.ehloHost=localhost
```
*(Note: Because of `.gitignore`, this file is safely kept out of version control so your Google App Password is never exposed).*

### Deployment to Tomcat
1.  The project compiles all `.java` files from `src/main/java` into `src/main/webapp/WEB-INF/classes`.
2.  Apache Tomcat's `server.xml` or local `Catalina/localhost/library.xml` configuration points directly to the `src/main/webapp` folder.
3.  When Tomcat starts up, it reads the `WEB-INF/web.xml`, initializes the servlets lazily, applies the `AuthPageFilter` to restrict access to `.jsp` files, and begins accepting HTTP requests.
