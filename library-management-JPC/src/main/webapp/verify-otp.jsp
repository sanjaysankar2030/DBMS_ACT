<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Verify Your Account | JPC Library</title>
    <style>
        :root {
            --bg-from:   #f5f8ff;
            --bg-to:     #edf2fb;
            --panel:     #ffffff;
            --ink:       #13212d;
            --muted:     #61758a;
            --border:    #d6e0ed;
            --primary:   #0f766e;
            --primary-dk:#115e59;
            --accent:    #14b8a6;
            --err-bg:    #fff1f2;
            --err-text:  #b42318;
            --err-border:#fecdca;
            --ok-bg:     #ecfdf3;
            --ok-text:   #027a48;
            --ok-border: #abefc6;
            --info-bg:   #eff6ff;
            --info-text: #1d4ed8;
            --info-border:#bfdbfe;
            --shadow:    0 24px 64px rgba(15,23,42,0.10);
        }

        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        body {
            min-height: 100vh;
            font-family: "Segoe UI", system-ui, sans-serif;
            color: var(--ink);
            background:
                radial-gradient(circle at 15% 20%, rgba(15,118,110,0.13) 0%, transparent 38%),
                radial-gradient(circle at 85% 80%, rgba(20,184,166,0.10) 0%, transparent 32%),
                linear-gradient(180deg, var(--bg-from) 0%, var(--bg-to) 100%);
            display: grid;
            place-items: center;
            padding: 24px 16px;
        }

        /* ---- Card ---- */
        .card {
            width: min(520px, 100%);
            background: var(--panel);
            border: 1px solid rgba(214,224,237,0.85);
            border-radius: 28px;
            box-shadow: var(--shadow);
            padding: 52px 48px 48px;
            position: relative;
            overflow: hidden;
        }

        /* decorative circle top-right */
        .card::before {
            content: "";
            position: absolute;
            top: -80px; right: -80px;
            width: 240px; height: 240px;
            border-radius: 50%;
            background: radial-gradient(circle, rgba(20,184,166,0.12), transparent 70%);
            pointer-events: none;
        }

        /* ---- Icon badge ---- */
        .icon-badge {
            width: 68px; height: 68px;
            border-radius: 18px;
            background: linear-gradient(135deg, #0f766e 0%, #14b8a6 100%);
            display: grid;
            place-items: center;
            margin-bottom: 28px;
            box-shadow: 0 8px 24px rgba(15,118,110,0.28);
        }

        .icon-badge svg {
            width: 34px; height: 34px;
            stroke: #fff;
            fill: none;
            stroke-width: 2;
            stroke-linecap: round;
            stroke-linejoin: round;
        }

        /* ---- Headings ---- */
        h1 {
            font-size: 1.85rem;
            font-weight: 800;
            line-height: 1.1;
            margin-bottom: 10px;
            letter-spacing: -0.3px;
        }

        .sub {
            color: var(--muted);
            font-size: 0.97rem;
            line-height: 1.65;
            margin-bottom: 32px;
        }

        .sub strong {
            color: var(--ink);
            font-weight: 600;
        }

        /* ---- Alerts ---- */
        .alert {
            padding: 13px 16px;
            border-radius: 12px;
            font-size: 0.93rem;
            line-height: 1.55;
            border: 1px solid transparent;
            margin-bottom: 22px;
        }
        .alert.error  { background: var(--err-bg);  color: var(--err-text);  border-color: var(--err-border); }
        .alert.success{ background: var(--ok-bg);   color: var(--ok-text);   border-color: var(--ok-border);  }
        .alert.info   { background: var(--info-bg); color: var(--info-text); border-color: var(--info-border);}

        /* ---- OTP input group ---- */
        .otp-group {
            display: flex;
            gap: 10px;
            justify-content: center;
            margin-bottom: 8px;
        }

        .otp-digit {
            width: 54px; height: 64px;
            border: 2px solid var(--border);
            border-radius: 14px;
            background: #f9fbfd;
            font-size: 1.6rem;
            font-weight: 700;
            text-align: center;
            color: var(--ink);
            caret-color: var(--primary);
            transition: border-color 0.18s ease, box-shadow 0.18s ease, transform 0.12s ease;
            outline: none;
        }

        .otp-digit:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 4px rgba(20,184,166,0.20);
            transform: translateY(-2px);
        }

        .otp-digit.filled {
            border-color: var(--accent);
            background: #f0fdf9;
        }

        .otp-hint {
            text-align: center;
            color: var(--muted);
            font-size: 0.84rem;
            margin-bottom: 28px;
        }

        /* ---- Hidden aggregated input (submitted) ---- */
        #otpHidden { display: none; }

        /* ---- Submit button ---- */
        .btn-primary {
            width: 100%;
            padding: 15px;
            border: none;
            border-radius: 14px;
            background: linear-gradient(135deg, var(--primary) 0%, var(--accent) 100%);
            color: #fff;
            font-size: 1rem;
            font-weight: 700;
            cursor: pointer;
            transition: opacity 0.18s ease, transform 0.12s ease, box-shadow 0.18s ease;
            box-shadow: 0 6px 20px rgba(15,118,110,0.30);
            letter-spacing: 0.2px;
        }

        .btn-primary:hover  { opacity: 0.92; transform: translateY(-1px); }
        .btn-primary:active { transform: translateY(0); }

        /* ---- Divider ---- */
        .divider {
            display: flex;
            align-items: center;
            gap: 12px;
            margin: 24px 0 20px;
            color: var(--muted);
            font-size: 0.85rem;
        }
        .divider::before, .divider::after {
            content: "";
            flex: 1;
            height: 1px;
            background: var(--border);
        }

        /* ---- Resend form ---- */
        .resend-wrap {
            text-align: center;
        }

        .btn-ghost {
            background: none;
            border: 1.5px solid var(--border);
            border-radius: 12px;
            padding: 11px 22px;
            font-size: 0.93rem;
            font-weight: 600;
            color: var(--primary);
            cursor: pointer;
            transition: border-color 0.18s ease, background 0.18s ease;
        }
        .btn-ghost:hover {
            border-color: var(--accent);
            background: #f0fdf9;
        }

        /* ---- Back link ---- */
        .back-link {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 6px;
            margin-top: 28px;
            color: var(--muted);
            font-size: 0.92rem;
            text-decoration: none;
            transition: color 0.15s ease;
        }
        .back-link:hover { color: var(--primary); }
        .back-link svg { width: 16px; height: 16px; stroke: currentColor; fill: none; stroke-width: 2; stroke-linecap: round; stroke-linejoin: round; }

        /* ---- Expiry timer ---- */
        .timer-row {
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 6px;
            margin-top: 6px;
            margin-bottom: 18px;
            color: var(--muted);
            font-size: 0.85rem;
        }
        #timerVal { font-weight: 700; color: var(--primary); min-width: 36px; display: inline-block; }
        #timerVal.expired { color: var(--err-text); }

        @media (max-width: 560px) {
            .card { padding: 36px 22px 32px; }
            .otp-digit { width: 44px; height: 56px; font-size: 1.35rem; border-radius: 11px; }
            h1 { font-size: 1.5rem; }
        }
    </style>
</head>
<body>
<c:url value="/verify-otp" var="verifyOtpAction" />
<c:url value="/signup"     var="signupUrl"        />

<main class="card">

    <!-- Icon badge -->
    <div class="icon-badge" aria-hidden="true">
        <svg viewBox="0 0 24 24"><rect x="2" y="7" width="20" height="14" rx="3"/><path d="M16 7V5a4 4 0 0 0-8 0v2"/><circle cx="12" cy="14" r="1.5" fill="#fff" stroke="none"/></svg>
    </div>

    <h1>Verify your account</h1>
    <p class="sub">
        We emailed a 6-digit code to
        <c:choose>
            <c:when test="${not empty requestScope.email}">
                <strong><c:out value="${requestScope.email}"/></strong>
            </c:when>
            <c:otherwise>your inbox</c:otherwise>
        </c:choose>.
        Enter it below to activate your account.
    </p>

    <%-- Alerts --%>
    <c:if test="${not empty requestScope.errorMessage}">
        <div class="alert error" role="alert"><c:out value="${requestScope.errorMessage}"/></div>
    </c:if>
    <c:if test="${not empty requestScope.infoMessage}">
        <div class="alert info" role="status"><c:out value="${requestScope.infoMessage}"/></div>
    </c:if>

    <%-- Verification form --%>
    <form id="verifyForm" action="${verifyOtpAction}" method="post" novalidate>
        <input type="hidden" name="action" value="verify">
        <input type="hidden" name="email" value="${requestScope.email}">
        <input type="hidden" id="otpHidden" name="otp">

        <div class="otp-group" id="otpGroup" role="group" aria-label="One-time verification code">
            <input class="otp-digit" id="d0" type="text" inputmode="numeric" maxlength="1" autocomplete="one-time-code" aria-label="Digit 1">
            <input class="otp-digit" id="d1" type="text" inputmode="numeric" maxlength="1" aria-label="Digit 2">
            <input class="otp-digit" id="d2" type="text" inputmode="numeric" maxlength="1" aria-label="Digit 3">
            <input class="otp-digit" id="d3" type="text" inputmode="numeric" maxlength="1" aria-label="Digit 4">
            <input class="otp-digit" id="d4" type="text" inputmode="numeric" maxlength="1" aria-label="Digit 5">
            <input class="otp-digit" id="d5" type="text" inputmode="numeric" maxlength="1" aria-label="Digit 6">
        </div>

        <p class="otp-hint">Enter the 6-digit code from your email</p>

        <div class="timer-row" aria-live="polite">
            <svg viewBox="0 0 24 24" width="14" height="14" stroke="currentColor" fill="none" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                <circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/>
            </svg>
            Code expires in <span id="timerVal">10:00</span>
        </div>

        <button class="btn-primary" id="verifyBtn" type="submit">Verify Account</button>
    </form>

    <div class="divider">or</div>

    <%-- Resend form --%>
    <div class="resend-wrap">
        <form action="${verifyOtpAction}" method="post">
            <input type="hidden" name="action" value="resend">
            <input type="hidden" name="email"  value="${requestScope.email}">
            <button class="btn-ghost" type="submit" id="resendBtn">Resend code</button>
        </form>
    </div>

    <a class="back-link" href="${signupUrl}">
        <svg viewBox="0 0 24 24"><polyline points="15 18 9 12 15 6"/></svg>
        Back to sign up
    </a>
</main>

<script>
    (() => {
        // ---- OTP digit boxes ----
        const digits  = Array.from(document.querySelectorAll('.otp-digit'));
        const hidden  = document.getElementById('otpHidden');
        const form    = document.getElementById('verifyForm');
        const verifyBtn = document.getElementById('verifyBtn');

        function syncHidden() {
            hidden.value = digits.map(d => d.value).join('');
            digits.forEach(d => d.classList.toggle('filled', d.value.length === 1));
        }

        digits.forEach((input, idx) => {
            input.addEventListener('input', e => {
                // Strip non-digits and keep only 1 character
                input.value = input.value.replace(/\D/g, '').slice(-1);
                syncHidden();
                if (input.value && idx < digits.length - 1) {
                    digits[idx + 1].focus();
                }
                // Auto-submit when all 6 digits entered
                if (hidden.value.length === 6) {
                    verifyBtn.click();
                }
            });

            input.addEventListener('keydown', e => {
                if (e.key === 'Backspace' && !input.value && idx > 0) {
                    digits[idx - 1].focus();
                }
                if (e.key === 'ArrowLeft'  && idx > 0)                  digits[idx - 1].focus();
                if (e.key === 'ArrowRight' && idx < digits.length - 1)  digits[idx + 1].focus();
            });

            input.addEventListener('paste', e => {
                e.preventDefault();
                const pasted = (e.clipboardData || window.clipboardData)
                    .getData('text').replace(/\D/g, '').slice(0, 6);
                pasted.split('').forEach((ch, i) => {
                    if (digits[i]) digits[i].value = ch;
                });
                syncHidden();
                const next = Math.min(pasted.length, digits.length - 1);
                digits[next].focus();
                if (pasted.length === 6) verifyBtn.click();
            });
        });

        form.addEventListener('submit', e => {
            syncHidden();
            if (hidden.value.length !== 6) {
                e.preventDefault();
                digits[0].focus();
            }
        });

        // Focus first empty box on load
        const firstEmpty = digits.find(d => !d.value) || digits[0];
        firstEmpty.focus();

        // ---- Countdown timer (10 minutes = 600 s) ----
        const timerEl = document.getElementById('timerVal');
        let remaining = 10 * 60;

        function formatTime(s) {
            const m = Math.floor(s / 60);
            const sec = s % 60;
            return String(m).padStart(2,'0') + ':' + String(sec).padStart(2,'0');
        }

        const tick = setInterval(() => {
            remaining--;
            if (remaining <= 0) {
                clearInterval(tick);
                timerEl.textContent = 'expired';
                timerEl.classList.add('expired');
            } else {
                timerEl.textContent = formatTime(remaining);
            }
        }, 1000);

        timerEl.textContent = formatTime(remaining);
    })();
</script>
</body>
</html>
