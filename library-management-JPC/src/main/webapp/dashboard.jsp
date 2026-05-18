<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard | JPC Library</title>
    <style>
        :root {
            --bg: #f4f7fb;
            --panel: #ffffff;
            --panel-alt: #f8fbff;
            --ink: #13212d;
            --muted: #6a7b8d;
            --border: #dbe5ee;
            --primary: #0f766e;
            --secondary: #1d4ed8;
            --accent: #f59e0b;
            --danger: #dc2626;
            --shadow: 0 16px 45px rgba(15, 23, 42, 0.08);
        }
        * { box-sizing: border-box; }
        body {
            margin: 0;
            font-family: "Segoe UI", Tahoma, Geneva, Verdana, sans-serif;
            background: radial-gradient(circle at top right, rgba(15,118,110,0.08), transparent 24%),
                        linear-gradient(180deg, #f7fafc 0%, #eef4f8 100%);
            color: var(--ink);
        }
        .page { width: min(1180px, calc(100% - 32px)); margin: 24px auto 40px; }

        /* ── Hero ── */
        .hero {
            background: linear-gradient(140deg, #123c4f 0%, #0f766e 62%, #2dd4bf 100%);
            color: #f8fafc; border-radius: 28px; padding: 34px 34px 28px;
            box-shadow: var(--shadow);
        }
        .topbar { display: flex; justify-content: space-between; align-items: flex-start; gap: 18px; flex-wrap: wrap; }
        .eyebrow { font-size: 0.82rem; text-transform: uppercase; letter-spacing: 0.08em; color: rgba(248,250,252,0.78); margin-bottom: 10px; }
        .role-badge-hero { display: inline-block; background: rgba(255,255,255,0.18); border: 1px solid rgba(255,255,255,0.28); border-radius: 999px; padding: 4px 14px; font-size: 0.78rem; font-weight: 700; letter-spacing: 0.1em; margin-left: 10px; vertical-align: middle; }
        .hero h1 { margin: 0; font-size: clamp(2rem, 4vw, 3rem); line-height: 1.08; }
        .hero p { margin: 10px 0 0; max-width: 620px; color: rgba(248,250,252,0.85); line-height: 1.7; }
        .actions { display: flex; gap: 12px; flex-wrap: wrap; }
        .button, .button-ghost, .btn-sm {
            appearance: none; border: none; border-radius: 14px; padding: 13px 18px;
            font-size: 0.95rem; font-weight: 700; cursor: pointer; text-decoration: none;
            display: inline-flex; align-items: center; justify-content: center;
        }
        .button { background: #ffffff; color: var(--primary); }
        .button-ghost { background: rgba(255,255,255,0.12); color: #ffffff; border: 1px solid rgba(255,255,255,0.18); }
        .btn-sm { padding: 7px 14px; font-size: 0.83rem; border-radius: 10px; }
        .btn-danger { background: linear-gradient(135deg, #dc2626 0%, #f97316 100%); color: #fff; }

        /* ── Metrics ── */
        .metrics { display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 16px; margin-top: 24px; }
        .metric { background: rgba(255,255,255,0.1); border: 1px solid rgba(255,255,255,0.14); border-radius: 18px; padding: 18px; }
        .metric span { display: block; font-size: 0.9rem; color: rgba(248,250,252,0.8); margin-bottom: 10px; }
        .metric strong { display: block; font-size: 2rem; line-height: 1; }

        /* ── Content grid ── */
        .content { display: grid; grid-template-columns: 1.2fr 0.8fr; gap: 20px; margin-top: 22px; }
        .card { background: var(--panel); border: 1px solid var(--border); border-radius: 22px; padding: 24px; box-shadow: 0 10px 26px rgba(15,23,42,0.04); margin-bottom: 20px; }
        .card h2 { margin: 0 0 6px; font-size: 1.25rem; }
        .subtle { margin: 0 0 20px; color: var(--muted); line-height: 1.6; }

        /* ── Activity & Loans ── */
        .activity-list { display: grid; gap: 14px; max-height: 500px; overflow-y: auto; padding-right: 8px; }
        .activity-item { border: 1px solid var(--border); border-radius: 16px; padding: 16px; background: var(--panel-alt); }
        .activity-row { display: flex; justify-content: space-between; align-items: center; gap: 16px; flex-wrap: wrap; }
        .activity-title { font-weight: 700; margin-bottom: 6px; }
        .activity-meta { color: var(--muted); font-size: 0.92rem; }
        .badge { display: inline-flex; align-items: center; padding: 7px 11px; border-radius: 999px; background: #e0f2fe; color: #0c4a6e; font-size: 0.82rem; font-weight: 700; text-transform: uppercase; letter-spacing: 0.04em; }
        .badge.returned { background: #dcfce7; color: #14532d; }
        .badge.overdue { background: #fef3c7; color: #92400e; }
        
        .loans-table { width: 100%; border-collapse: collapse; }
        .loans-table th { padding: 11px 14px; text-align: left; font-size: 0.78rem; text-transform: uppercase; letter-spacing: 0.06em; color: var(--muted); background: #f6fafe; border-bottom: 1px solid var(--border); }
        .loans-table td { padding: 13px 14px; border-bottom: 1px solid var(--border); vertical-align: middle; font-size: 0.92rem; }
        .overdue-row td { background: #fff9f9 !important; }
        .fine-badge { display: inline-block; background: #fee2e2; color: #b91c1c; border-radius: 999px; padding: 3px 10px; font-size: 0.8rem; font-weight: 700; }
        .ok-badge { display: inline-block; background: #dcfce7; color: #15803d; border-radius: 999px; padding: 3px 10px; font-size: 0.8rem; font-weight: 700; }

        /* ── Quick links ── */
        .quick-links { display: grid; gap: 14px; }
        .link-card { border: 1px solid var(--border); border-radius: 18px; padding: 18px; background: linear-gradient(180deg, #ffffff 0%, #f9fbfd 100%); }
        .link-card strong { display: block; margin-bottom: 8px; font-size: 1rem; }
        .link-card p { margin: 0 0 14px; color: var(--muted); line-height: 1.55; }
        .link-card a { color: var(--secondary); text-decoration: none; font-weight: 700; }

        /* ── Empty state ── */
        .empty-state { border: 1px dashed var(--border); border-radius: 18px; padding: 28px 20px; text-align: center; color: var(--muted); background: #fbfdff; }

        /* ── Alert banners ── */
        .alert { border-radius: 16px; padding: 14px 18px; margin-bottom: 18px; font-weight: 500; }
        .alert-success { background: #ecfdf3; border: 1px solid #abefc6; color: #027a48; }
        .alert-error   { background: #fff1f2; border: 1px solid #fecdca; color: #b42318; }

        /* ── Admin panel ── */
        .admin-section { margin-top: 24px; }
        .admin-header { display: flex; align-items: center; gap: 12px; margin-bottom: 16px; }
        .admin-label { background: linear-gradient(135deg, #7c3aed, #4f46e5); color: #fff; border-radius: 999px; padding: 5px 16px; font-size: 0.8rem; font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; }
        .users-table { width: 100%; border-collapse: collapse; font-size: 0.93rem; }
        .users-table th { background: #f1f5f9; padding: 11px 14px; text-align: left; font-size: 0.8rem; text-transform: uppercase; letter-spacing: 0.06em; color: var(--muted); border-bottom: 1px solid var(--border); }
        .users-table td { padding: 13px 14px; border-bottom: 1px solid var(--border); vertical-align: middle; }
        .role-pill { display: inline-block; padding: 3px 11px; border-radius: 999px; font-size: 0.78rem; font-weight: 700; }
        .role-admin { background: #ede9fe; color: #5b21b6; }
        .role-user  { background: #f0fdf4; color: #15803d; }
        .status-dot { display: inline-block; width: 8px; height: 8px; border-radius: 50%; margin-right: 6px; }
        .dot-active   { background: #22c55e; }
        .dot-inactive { background: #94a3b8; }
        .action-btn { appearance: none; border: none; border-radius: 8px; padding: 6px 12px; font-size: 0.82rem; font-weight: 600; cursor: pointer; margin-right: 4px; }
        .btn-role   { background: #ede9fe; color: #5b21b6; }
        .btn-enable { background: #dcfce7; color: #15803d; }
        .btn-disable{ background: #fee2e2; color: #b91c1c; }
        .system-stats { display: grid; grid-template-columns: repeat(3, 1fr); gap: 14px; margin-bottom: 20px; }
        .stat-box { background: linear-gradient(135deg, #f8fafc, #eef4f8); border: 1px solid var(--border); border-radius: 16px; padding: 16px; text-align: center; }
        .stat-box span { display: block; font-size: 0.85rem; color: var(--muted); margin-bottom: 6px; }
        .stat-box strong { font-size: 1.8rem; color: var(--primary); }

        .user-loans-card { border: 1px solid #c4b5fd; border-radius: 20px; padding: 20px; background: linear-gradient(180deg, #faf5ff, #f5f3ff); margin-bottom: 14px; }
        .user-loans-card h3 { margin: 0 0 4px; font-size: 1rem; }
        .user-email { color: var(--muted); font-size: 0.87rem; margin-bottom: 14px; }

        @media (max-width: 960px) { .metrics, .content, .system-stats { grid-template-columns: 1fr; } }
    </style>
</head>
<body>
<c:url value="/books" var="booksPageUrl" />
<c:url value="/books/return" var="returnBookAction" />
<c:url value="/logout" var="logoutAction" />
<c:url value="/admin/users" var="adminUsersUrl" />

<main class="page">
    <c:if test="${not empty requestScope.message}">
        <div class="alert alert-success"><c:out value="${requestScope.message}" /></div>
    </c:if>
    <c:if test="${not empty requestScope.errorMessage}">
        <div class="alert alert-error"><c:out value="${requestScope.errorMessage}" /></div>
    </c:if>

    <section class="hero">
        <div class="topbar">
            <div>
                <div class="eyebrow">JPC Library Dashboard</div>
                <h1>
                    Welcome, <c:out value="${sessionScope.userName}" default="Reader" />.
                    <c:if test="${sessionScope.isAdmin}">
                        <span class="role-badge-hero">&#9670; ADMIN</span>
                    </c:if>
                </h1>
                <p>
                    <c:choose>
                        <c:when test="${sessionScope.isAdmin}">
                            You have full admin access. Manage users, books, and all library transactions from this panel.
                        </c:when>
                        <c:otherwise>
                            Browse and borrow books from the library catalogue. Return them before the due date!
                        </c:otherwise>
                    </c:choose>
                </p>
            </div>
            <div class="actions">
                <a class="button" href="${booksPageUrl}">Browse Books</a>
                <form action="${logoutAction}" method="post">
                    <button class="button-ghost" type="submit">Logout</button>
                </form>
            </div>
        </div>

        <div class="metrics">
            <div class="metric">
                <span>Total Books</span>
                <strong><c:out value="${requestScope.booksCount}" default="0" /></strong>
            </div>
            <div class="metric">
                <span>Available Copies</span>
                <strong><c:out value="${requestScope.availableBooks}" default="0" /></strong>
            </div>
            <div class="metric">
                <span>My Active Loans</span>
                <strong><c:out value="${requestScope.activeLoans}" default="0" /></strong>
            </div>
            <div class="metric">
                <span>My Overdue</span>
                <strong><c:out value="${requestScope.pendingReturns}" default="0" /></strong>
            </div>
        </div>
    </section>

    <%-- ═══════════════════════════════════════════════════════
         ADMIN PANEL — visible only to ADMIN users
    ═══════════════════════════════════════════════════════ --%>
    <c:if test="${sessionScope.isAdmin}">
        <section class="admin-section card">
            <div class="admin-header">
                <span class="admin-label">&#9670; Admin Panel</span>
                <h2>User Management</h2>
            </div>

            <%-- System-wide stats --%>
            <div class="system-stats">
                <div class="stat-box">
                    <span>Registered Users</span>
                    <strong><c:out value="${requestScope.totalUsers}" default="0" /></strong>
                </div>
                <div class="stat-box">
                    <span>Total Loans</span>
                    <strong><c:out value="${requestScope.totalLoans}" default="0" /></strong>
                </div>
                <div class="stat-box">
                    <span>System Active Loans</span>
                    <strong><c:out value="${requestScope.systemActiveLoans}" default="0" /></strong>
                </div>
            </div>

            <%-- User table --%>
            <c:choose>
                <c:when test="${not empty requestScope.allUsers}">
                    <div style="overflow-x:auto;">
                        <table class="users-table">
                            <thead>
                                <tr>
                                    <th>ID</th>
                                    <th>Name</th>
                                    <th>Email</th>
                                    <th>Role</th>
                                    <th>Status</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="u" items="${requestScope.allUsers}">
                                    <tr>
                                        <td>#<c:out value="${u.id}" /></td>
                                        <td><strong><c:out value="${u.fullName}" /></strong></td>
                                        <td><c:out value="${u.email}" /></td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${u.role == 'ADMIN'}"><span class="role-pill role-admin">ADMIN</span></c:when>
                                                <c:otherwise><span class="role-pill role-user">USER</span></c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${u.active}"><span class="status-dot dot-active"></span>Active</c:when>
                                                <c:otherwise><span class="status-dot dot-inactive"></span>Disabled</c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <c:if test="${u.id != sessionScope.userId}">
                                                <form style="display:inline" action="${adminUsersUrl}" method="post">
                                                    <input type="hidden" name="action" value="setRole">
                                                    <input type="hidden" name="userId" value="${u.id}">
                                                    <c:choose>
                                                        <c:when test="${u.role == 'ADMIN'}">
                                                            <input type="hidden" name="role" value="USER">
                                                            <button class="action-btn btn-role" type="submit">Make User</button>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <input type="hidden" name="role" value="ADMIN">
                                                            <button class="action-btn btn-role" type="submit">Make Admin</button>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </form>
                                                <form style="display:inline" action="${adminUsersUrl}" method="post">
                                                    <input type="hidden" name="action" value="toggleActive">
                                                    <input type="hidden" name="userId" value="${u.id}">
                                                    <c:choose>
                                                        <c:when test="${u.active}">
                                                            <input type="hidden" name="active" value="false">
                                                            <button class="action-btn btn-disable" type="submit">Disable</button>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <input type="hidden" name="active" value="true">
                                                            <button class="action-btn btn-enable" type="submit">Enable</button>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </form>
                                            </c:if>
                                            <c:if test="${u.id == sessionScope.userId}">
                                                <span style="color:var(--muted);font-size:0.82rem;">You</span>
                                            </c:if>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="empty-state">No users registered yet.</div>
                </c:otherwise>
            </c:choose>
        </section>

        <%-- ADMIN: All Users Active Loans --%>
        <section class="admin-section card" style="border-color:#c4b5fd;">
            <div class="admin-header">
                <span class="admin-label">&#9670; Admin Review</span>
                <h2>All Users' Active Loans</h2>
            </div>
            <p class="subtle">Review books currently borrowed by every user across the system.</p>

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
                                                    <c:when test="${loan.status == 'OVERDUE'}"><span class="fine-badge">Overdue</span></c:when>
                                                    <c:otherwise><span class="ok-badge">Active</span></c:otherwise>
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
    </c:if>

    <%-- ═══════════════════════════════════════════════════════
         CONTENT — shown to all users
    ═══════════════════════════════════════════════════════ --%>
    <section class="content">
        <div>
            <%-- User's Active Loans (Easy Return on Home Tab) --%>
            <article class="card">
                <h2>My Active Loans</h2>
                <p class="subtle">Books you currently have borrowed. Click <strong>Return</strong> to calculate fine and return easily.</p>
                
                <c:choose>
                    <c:when test="${not empty requestScope.myActiveLoans}">
                        <div style="overflow-x:auto;">
                            <table class="loans-table">
                                <thead>
                                    <tr>
                                        <th>#</th>
                                        <th>Book ID</th>
                                        <th>Due Date</th>
                                        <th>Action</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="loan" items="${requestScope.myActiveLoans}">
                                        <tr class="${loan.status == 'OVERDUE' ? 'overdue-row' : ''}">
                                            <td>#${loan.id}</td>
                                            <td>Book&nbsp;#${loan.bookId}</td>
                                            <td>
                                                <c:out value="${loan.dueAt}" />
                                                <c:if test="${loan.status == 'OVERDUE'}">
                                                    <br><span class="fine-badge">OVERDUE</span>
                                                </c:if>
                                            </td>
                                            <td>
                                                <form action="${returnBookAction}" method="post" style="display:inline">
                                                    <input type="hidden" name="transactionId" value="${loan.id}">
                                                    <button class="btn-sm btn-danger" type="submit"
                                                        onclick="return confirm('Return Book #${loan.bookId}? Fine will be auto-calculated.')">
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
                        <div class="empty-state">You have no active loans right now.</div>
                    </c:otherwise>
                </c:choose>
            </article>

            <%-- Full Transaction History --%>
            <article class="card">
                <h2>Transaction History</h2>
                <p class="subtle">
                    <c:choose>
                        <c:when test="${sessionScope.isAdmin}">Your personal borrowing history (all past and present).</c:when>
                        <c:otherwise>Your full borrowing history.</c:otherwise>
                    </c:choose>
                </p>

                <c:choose>
                    <c:when test="${not empty requestScope.recentTransactions}">
                        <div class="activity-list">
                            <c:forEach var="tx" items="${requestScope.recentTransactions}">
                                <div class="activity-item">
                                    <div class="activity-row">
                                        <div>
                                            <div class="activity-title">Transaction #${tx.id} &mdash; Book #${tx.bookId}</div>
                                            <div class="activity-meta">
                                                Borrowed: ${tx.borrowedAt}
                                                <c:if test="${not empty tx.dueAt}"> &nbsp;|&nbsp; Due: ${tx.dueAt}</c:if>
                                                <c:if test="${not empty tx.returnedAt}"> &nbsp;|&nbsp; Returned: ${tx.returnedAt}</c:if>
                                            </div>
                                        </div>
                                        <c:choose>
                                            <c:when test="${tx.status == 'RETURNED'}"><span class="badge returned">Returned</span></c:when>
                                            <c:when test="${tx.status == 'OVERDUE'}"><span class="badge overdue">Overdue</span></c:when>
                                            <c:otherwise><span class="badge">${tx.status}</span></c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>
                            </c:forEach>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="empty-state">No borrowing activity yet. Head to Books to borrow your first title!</div>
                    </c:otherwise>
                </c:choose>
            </article>
        </div>

        <aside class="card" style="align-self: start;">
            <h2>Quick Actions</h2>
            <p class="subtle">Jump into common tasks.</p>

            <div class="quick-links">
                <div class="link-card">
                    <strong>Browse &amp; Borrow Books</strong>
                    <p>View all available titles, borrow a book, or return one you have.</p>
                    <a href="${booksPageUrl}">Go to Books &rarr;</a>
                </div>

                <c:if test="${sessionScope.isAdmin}">
                    <div class="link-card" style="border-color:#c4b5fd;">
                        <strong>&#9670; Add New Book</strong>
                        <p>As admin, you can add new titles directly from the Books page.</p>
                        <a href="${booksPageUrl}#add-book" style="color:#7c3aed;">Add a Book &rarr;</a>
                    </div>
                </c:if>

                <div class="link-card">
                    <strong>Signed-in as</strong>
                    <p>
                        <strong><c:out value="${sessionScope.userEmail}" default="Not available" /></strong><br>
                        Role: <strong><c:out value="${sessionScope.userRole}" default="USER" /></strong>
                    </p>
                </div>
            </div>
        </aside>
    </section>
</main>
</body>
</html>
