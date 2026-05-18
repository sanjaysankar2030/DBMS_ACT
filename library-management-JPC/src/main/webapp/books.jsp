<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Books | JPC Library</title>
    <style>
        :root {
            --bg: #f3f6fb; --panel: #ffffff; --soft: #f8fbff;
            --ink: #12202b; --muted: #66788a; --border: #d9e4ee;
            --primary: #0f766e; --secondary: #1d4ed8;
            --danger: #dc2626; --warn: #b45309; --success: #16a34a;
            --shadow: 0 18px 48px rgba(15,23,42,0.06);
        }
        * { box-sizing: border-box; }
        body { margin: 0; font-family: "Segoe UI", Tahoma, Geneva, Verdana, sans-serif; color: var(--ink);
               background: radial-gradient(circle at top left,rgba(29,78,216,0.08),transparent 22%),linear-gradient(180deg,#f7fafc 0%,#edf3f8 100%); }
        .page { width: min(1280px,calc(100% - 32px)); margin: 22px auto 48px; display: grid; gap: 22px; }

        /* Hero */
        .hero { background: linear-gradient(140deg,#1f2937 0%,#1d4ed8 60%,#38bdf8 100%); color:#f8fafc; border-radius:28px; padding:30px 30px 26px; box-shadow:var(--shadow); }
        .hero-top { display:flex; justify-content:space-between; align-items:flex-start; gap:16px; flex-wrap:wrap; }
        .hero h1 { margin:0 0 10px; font-size:clamp(1.8rem,3.5vw,2.6rem); }
        .hero p { margin:0; max-width:720px; line-height:1.7; color:rgba(248,250,252,0.84); }
        .hero-actions { display:flex; gap:12px; flex-wrap:wrap; }
        .solid-link,.ghost-link { display:inline-flex; align-items:center; padding:12px 16px; border-radius:14px; text-decoration:none; font-weight:700; border:none; cursor:pointer; font-size:0.95rem; }
        .solid-link { background:#fff; color:var(--secondary); }
        .ghost-link { background:rgba(255,255,255,0.12); border:1px solid rgba(255,255,255,0.18); color:#fff; }

        /* Alert banners */
        .alert { padding:14px 18px; border-radius:14px; font-weight:500; display:flex; align-items:center; gap:10px; }
        .alert-success { background:#ecfdf3; border:1px solid #abefc6; color:#027a48; }
        .alert-error   { background:#fff1f2; border:1px solid #fecdca; color:#b42318; }
        .alert-warn    { background:#fffbeb; border:1px solid #fde68a; color:#92400e; }

        /* Cards */
        .card { background:var(--panel); border:1px solid var(--border); border-radius:22px; padding:24px; box-shadow:0 10px 24px rgba(15,23,42,0.04); }
        .card h2 { margin:0 0 6px; font-size:1.2rem; }
        .subtle { margin:0 0 18px; color:var(--muted); line-height:1.6; font-size:0.93rem; }
        .section-header { display:flex; align-items:center; gap:10px; margin-bottom:14px; }
        .section-label { background:linear-gradient(135deg,#7c3aed,#4f46e5); color:#fff; border-radius:999px; padding:3px 13px; font-size:0.75rem; font-weight:700; letter-spacing:0.07em; text-transform:uppercase; }

        /* Two column layout */
        .two-col { display:grid; grid-template-columns:420px 1fr; gap:22px; align-items:start; }

        /* Forms */
        .form-stack { display:grid; gap:13px; }
        .field { display:grid; gap:6px; }
        label { font-size:0.91rem; font-weight:600; color:#243445; }
        input,select { width:100%; padding:12px 14px; border-radius:13px; border:1px solid var(--border); background:#fbfdff; font-size:0.95rem; transition:border-color 0.2s,box-shadow 0.2s; }
        input:focus,select:focus { outline:none; border-color:rgba(15,118,110,0.55); box-shadow:0 0 0 4px rgba(20,184,166,0.14); }
        .btn { border:none; border-radius:13px; padding:13px 16px; font-size:0.94rem; font-weight:700; cursor:pointer; color:#fff; }
        .btn-primary { background:linear-gradient(135deg,var(--primary) 0%,#14b8a6 100%); }
        .btn-danger  { background:linear-gradient(135deg,#dc2626 0%,#f97316 100%); }
        .btn-admin   { background:linear-gradient(135deg,#7c3aed 0%,#4f46e5 100%); }
        .btn-sm { padding:7px 14px; font-size:0.83rem; border-radius:10px; }

        /* My Loans table */
        .loans-table { width:100%; border-collapse:collapse; }
        .loans-table th { padding:11px 14px; text-align:left; font-size:0.78rem; text-transform:uppercase; letter-spacing:0.06em; color:var(--muted); background:#f6fafe; border-bottom:1px solid var(--border); }
        .loans-table td { padding:13px 14px; border-bottom:1px solid var(--border); vertical-align:middle; font-size:0.92rem; }
        .loans-table tr:last-child td { border-bottom:none; }
        .loans-table tr:hover td { background:#f8fbff; }
        .overdue-row td { background:#fff9f9 !important; }
        .fine-badge { display:inline-block; background:#fee2e2; color:#b91c1c; border-radius:999px; padding:3px 10px; font-size:0.8rem; font-weight:700; }
        .ok-badge   { display:inline-block; background:#dcfce7; color:#15803d; border-radius:999px; padding:3px 10px; font-size:0.8rem; font-weight:700; }
        .days-left  { display:inline-block; background:#e0f2fe; color:#0c4a6e; border-radius:999px; padding:3px 10px; font-size:0.8rem; font-weight:700; }

        /* Books catalogue */
        .books-table { width:100%; border-collapse:collapse; min-width:700px; }
        .books-table th { padding:13px 14px; text-align:left; font-size:0.8rem; text-transform:uppercase; letter-spacing:0.06em; color:var(--muted); background:#f6fafe; border-bottom:1px solid var(--border); }
        .books-table td { padding:14px; border-bottom:1px solid var(--border); vertical-align:middle; }
        .books-table tr:last-child td { border-bottom:none; }
        .title-strong { font-weight:700; display:block; }
        .title-sub { color:var(--muted); font-size:0.86rem; }
        .avail-pill { display:inline-flex; align-items:center; padding:5px 11px; border-radius:999px; font-weight:700; font-size:0.82rem; }
        .avail-ok  { background:#dcfce7; color:#166534; }
        .avail-low { background:#fef3c7; color:var(--warn); }
        .avail-none{ background:#fee2e2; color:#b91c1c; }
        .table-scroll { overflow-x:auto; border:1px solid var(--border); border-radius:18px; }

        /* Admin loans by user */
        .user-loans-card { border:1px solid #c4b5fd; border-radius:20px; padding:20px; background:linear-gradient(180deg,#faf5ff,#f5f3ff); margin-bottom:14px; }
        .user-loans-card h3 { margin:0 0 4px; font-size:1rem; }
        .user-email { color:var(--muted); font-size:0.87rem; margin-bottom:14px; }
        .empty-state { padding:28px 20px; text-align:center; color:var(--muted); border:1px dashed var(--border); border-radius:18px; background:#fbfdff; }

        @media(max-width:1040px) { .two-col { grid-template-columns:1fr; } }
    </style>
</head>
<body>
<c:url value="/books/add"    var="addBookAction" />
<c:url value="/books/issue"  var="issueBookAction" />
<c:url value="/books/return" var="returnBookAction" />
<c:url value="/dashboard"    var="dashboardUrl" />
<c:url value="/logout"       var="logoutAction" />

<main class="page">

    <%-- Hero --%>
    <section class="hero">
        <div class="hero-top">
            <div>
                <h1>Library Books</h1>
                <p>Browse, borrow, and return books. Your active loans appear below — return with one click.</p>
            </div>
            <div class="hero-actions">
                <a class="solid-link" href="${dashboardUrl}">Dashboard</a>
                <form action="${logoutAction}" method="post" style="display:inline">
                    <button class="ghost-link" type="submit">Logout</button>
                </form>
            </div>
        </div>
    </section>

    <%-- Alerts --%>
    <c:if test="${not empty requestScope.message}">
        <div class="alert alert-success">&#10003; <c:out value="${requestScope.message}" /></div>
    </c:if>
    <c:if test="${not empty requestScope.errorMessage}">
        <div class="alert alert-error">&#9888; <c:out value="${requestScope.errorMessage}" /></div>
    </c:if>
    <c:if test="${requestScope.hasOverdue}">
        <div class="alert alert-warn">
            &#9888; You have <strong>overdue book(s)</strong>. A fine of <strong>&#8377;10/day</strong> is applied.
            You cannot borrow new books until all overdue books are returned.
        </div>
    </c:if>

    <%-- ══════════════════════════════════════════════════════
         MY ACTIVE LOANS — shown to everyone
    ══════════════════════════════════════════════════════ --%>
    <section class="card">
        <div class="section-header">
            <h2>My Active Loans</h2>
        </div>
        <p class="subtle">Books you currently have borrowed. Click <strong>Return</strong> to return a book — fines are calculated automatically.</p>

        <c:choose>
            <c:when test="${not empty requestScope.myLoans}">
                <div class="table-scroll">
                    <table class="loans-table">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Book ID</th>
                                <th>Borrowed On</th>
                                <th>Due Date</th>
                                <th>Status</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="loan" items="${requestScope.myLoans}">
                                <%-- Compute overdue via JSTL --%>
                                <tr class="${loan.status == 'OVERDUE' ? 'overdue-row' : ''}">
                                    <td>#${loan.id}</td>
                                    <td>Book&nbsp;#${loan.bookId}</td>
                                    <td>${loan.borrowedAt}</td>
                                    <td>
                                        <c:out value="${loan.dueAt}" />
                                        <c:if test="${loan.status == 'OVERDUE'}">
                                            <br><span class="fine-badge">OVERDUE — &#8377;10/day fine</span>
                                        </c:if>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${loan.status == 'OVERDUE'}">
                                                <span class="fine-badge">Overdue</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="ok-badge">On Time</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <form action="${returnBookAction}" method="post" style="display:inline">
                                            <input type="hidden" name="transactionId" value="${loan.id}">
                                            <button class="btn btn-danger btn-sm" type="submit"
                                                onclick="return confirm('Return Book #${loan.bookId}? Fine (if any) will be auto-calculated.')">
                                                &#8617; Return
                                            </button>
                                        </form>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </c:when>
            <c:otherwise>
                <div class="empty-state">You have no active loans right now. Browse the catalogue below to borrow a book.</div>
            </c:otherwise>
        </c:choose>
    </section>

    <%-- ══════════════════════════════════════════════════════
         ADMIN — ALL USERS' ACTIVE LOANS grouped by user
    ══════════════════════════════════════════════════════ --%>
    <c:if test="${sessionScope.isAdmin}">
        <section class="card" style="border-color:#c4b5fd;">
            <div class="section-header">
                <span class="section-label">&#9670; Admin</span>
                <h2>All Users' Active Loans</h2>
            </div>
            <p class="subtle">Books currently borrowed by every user. Return can be processed by the user themselves.</p>

            <c:choose>
                <c:when test="${not empty requestScope.loansByUser}">
                    <c:forEach var="entry" items="${requestScope.loansByUser}">
                        <c:set var="borrower" value="${requestScope.userMap[entry.key]}" />
                        <div class="user-loans-card">
                            <h3>&#128100; <c:out value="${borrower.fullName}" default="User #${entry.key}" /></h3>
                            <div class="user-email"><c:out value="${borrower.email}" default="" /></div>
                            <table class="loans-table" style="background:transparent">
                                <thead>
                                    <tr>
                                        <th>Txn #</th>
                                        <th>Book ID</th>
                                        <th>Borrowed</th>
                                        <th>Due</th>
                                        <th>Status</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="loan" items="${entry.value}">
                                        <tr>
                                            <td>#${loan.id}</td>
                                            <td>Book&nbsp;#${loan.bookId}</td>
                                            <td style="font-size:0.87rem;color:var(--muted)">${loan.borrowedAt}</td>
                                            <td style="font-size:0.87rem">${loan.dueAt}</td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${loan.status == 'OVERDUE'}">
                                                        <span class="fine-badge">Overdue</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="ok-badge">Active</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </c:forEach>
                </c:when>
                <c:otherwise>
                    <div class="empty-state">No active loans across any user right now.</div>
                </c:otherwise>
            </c:choose>
        </section>

        <%-- Admin: Add Book form --%>
        <section class="card" id="add-book" style="border-color:#a7f3d0;">
            <div class="section-header">
                <span class="section-label" style="background:linear-gradient(135deg,#0f766e,#14b8a6);">&#9670; Admin</span>
                <h2>Add New Book</h2>
            </div>
            <p class="subtle">Register a new title into the library catalogue.</p>
            <form action="${addBookAction}" method="post" novalidate class="form-stack">
                <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px">
                    <div class="field"><label for="title">Title *</label><input id="title" name="title" type="text" maxlength="255" placeholder="Book title" required></div>
                    <div class="field"><label for="author">Author *</label><input id="author" name="author" type="text" maxlength="255" placeholder="Author name" required></div>
                </div>
                <div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:12px">
                    <div class="field"><label for="isbn">ISBN</label><input id="isbn" name="isbn" type="text" maxlength="20" placeholder="Optional"></div>
                    <div class="field"><label for="publishedYear">Year</label><input id="publishedYear" name="publishedYear" type="number" min="1000" max="9999" placeholder="2026"></div>
                    <div class="field"><label for="totalCopies">Copies *</label><input id="totalCopies" name="totalCopies" type="number" min="1" placeholder="1" required></div>
                </div>
                <div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:12px">
                    <div class="field"><label for="publisher">Publisher</label><input id="publisher" name="publisher" type="text" maxlength="255" placeholder="Optional"></div>
                    <div class="field"><label for="category">Category</label><input id="category" name="category" type="text" maxlength="100" placeholder="Optional"></div>
                    <div class="field"><label for="shelfLocation">Shelf</label><input id="shelfLocation" name="shelfLocation" type="text" maxlength="50" placeholder="A-12"></div>
                </div>
                <button class="btn btn-primary" type="submit" style="max-width:200px">Add Book</button>
            </form>
        </section>
    </c:if>

    <%-- ══════════════════════════════════════════════════════
         BOOK CATALOGUE with inline Borrow
    ══════════════════════════════════════════════════════ --%>
    <section class="card">
        <h2>Book Catalogue</h2>
        <p class="subtle">
            Click <strong>Borrow</strong> on any available book.
            Default loan period is <strong>14 days</strong>.
            <c:if test="${requestScope.hasOverdue}">
                <span style="color:var(--danger);font-weight:700"> You must return overdue books before borrowing.</span>
            </c:if>
        </p>

        <c:choose>
            <c:when test="${not empty requestScope.books}">
                <div class="table-scroll">
                    <table class="books-table">
                        <thead>
                            <tr>
                                <th>Title</th>
                                <th>Author</th>
                                <th>Category</th>
                                <th>Shelf</th>
                                <th>Copies</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="book" items="${requestScope.books}">
                                <tr>
                                    <td>
                                        <span class="title-strong"><c:out value="${book.title}" /></span>
                                        <span class="title-sub">ID #${book.id} &nbsp;|&nbsp; <c:out value="${book.isbn}" default="No ISBN" /></span>
                                    </td>
                                    <td><c:out value="${book.author}" /></td>
                                    <td><c:out value="${book.category}" default="—" /></td>
                                    <td><c:out value="${book.shelfLocation}" default="—" /></td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${book.availableCopies == 0}">
                                                <span class="avail-pill avail-none">Out of stock</span>
                                            </c:when>
                                            <c:when test="${book.availableCopies le 1}">
                                                <span class="avail-pill avail-low">${book.availableCopies}/${book.totalCopies} left</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="avail-pill avail-ok">${book.availableCopies}/${book.totalCopies}</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${book.availableCopies > 0 and not requestScope.hasOverdue}">
                                                <form action="${issueBookAction}" method="post" style="display:inline">
                                                    <input type="hidden" name="bookId" value="${book.id}">
                                                    <button class="btn btn-primary btn-sm" type="submit"
                                                        onclick="return confirm('Borrow &quot;<c:out value="${book.title}"/>&quot; for 14 days?')">
                                                        &#128218; Borrow
                                                    </button>
                                                </form>
                                            </c:when>
                                            <c:when test="${requestScope.hasOverdue}">
                                                <span style="color:var(--muted);font-size:0.83rem">Return overdue first</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span style="color:var(--muted);font-size:0.83rem">Unavailable</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </c:when>
            <c:otherwise>
                <div class="empty-state">No books in the catalogue yet.</div>
            </c:otherwise>
        </c:choose>
    </section>

</main>
</body>
</html>
