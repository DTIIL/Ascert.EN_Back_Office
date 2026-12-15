
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<%@ include file="/WEB-INF/views/common/sessionValidation.jsp" %>

<!DOCTYPE html>
<html>
<head>
    <title>Factory Provisioning Details | Ascert.EN</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@700&family=Inter:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/globals.css?v=16">

</head>

<body>

<section class="app-shell">

    <%@ include file="/WEB-INF/views/common/sidenav.jsp" %>

    <main class="app-content">

            <section class="factory-details-page">

                <!-- Page Header -->
                <div class="detail-header-section">

                    <a href="${pageContext.request.contextPath}/factoryprovising"
                       class="back-to-dashboard">
                        ← Back to provisioning
                    </a>

                    <span>
                        Last update:
                        <span class="device-last-updated">
                            <c:choose>
                                <c:when test="${not empty device.updatedAt}">
                                    <c:out value="${device.updatedAt}"/>
                                </c:when>
                                <c:otherwise>
                                    <c:out value="${device.createdAt}"/>
                                </c:otherwise>
                            </c:choose>
                        </span>
                    </span>

                </div>

                <div class="factory-page-title">
                    <h1>Factory Provisioning Details</h1>
                </div>

                <!-- Summary Card -->
                <div class="summary-card">

                    <div class="summary-details">

                        <div class="summary-content">
                            <span>Serial Number</span>
                            <span class="body-span">
                                <c:out value="${device.deviceId}"/>
                            </span>
                        </div>

                        <div class="summary-content">
                            <span>Secure Element ID</span>
                            <span class="body-span">
                                <c:out value="${device.secureElementId}" default="—"/>
                            </span>
                        </div>

                        <div class="summary-content">
                            <span>Factory ID</span>
                            <span class="body-span">
                                <c:out value="${device.factoryId}" default="—"/>
                            </span>
                        </div>

                        <div class="summary-content">
                            <span>Current Stage</span>
                            <span class="body-span">
                                <c:out value="${device.lifecycle}"/>
                            </span>
                        </div>

                        <div class="summary-content">
                            <span>Provisioning Status</span>
                            <c:choose>
                                <c:when test="${device.status eq 'Paired'}">
                                    <span class="status-pill tone-success">Paired</span>
                                </c:when>
                                <c:when test="${device.status eq 'Not Paired'}">
                                    <span class="status-pill tone-warning">Not Paired</span>
                                </c:when>
                                <c:when test="${device.status eq 'Suspended'}">
                                    <span class="status-pill tone-danger">Suspended</span>
                                </c:when>
                                <c:when test="${device.status eq 'Lost'}">
                                    <span class="status-pill tone-neutral">Lost</span>
                                </c:when>
                                <c:when test="${device.status eq 'Personalising'}">
                                    <span class="status-pill tone-neutral">Personalising</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="status-pill tone-neutral">
                                        <c:out value="${device.status}" default="—"/>
                                    </span>
                                </c:otherwise>
                            </c:choose>
                        </div>

                    </div>

                </div>

                <!-- Device Information and Key Details -->
                <div class="device-overview-grid">

                    <section class="detail-section">

                        <div class="detail-section-header">
                            Device Information
                        </div>

                        <div class="device-info-content">

                            <div class="device-info-item">
                                <span class="info-label">Serial Number</span>
                                <span class="info-value">
                                    <c:out value="${device.deviceId}" default="—"/>
                                </span>
                            </div>

                            <div class="device-info-item">
                                <span class="info-label">Factory ID</span>
                                <span class="info-value">
                                    <c:out value="${device.factoryId}" default="—"/>
                                </span>
                            </div>

                            <div class="device-info-item">
                                <span class="info-label">Secure Element ID</span>
                                <span class="info-value">
                                    <c:out value="${device.secureElementId}" default="—"/>
                                </span>
                            </div>

                            <div class="device-info-item">
                                <span class="info-label">Device State</span>
                                <span class="info-value">
                                    <c:out value="${device.lifecycle}"/>
                                </span>
                            </div>

                            <div class="device-info-item">
                                <span class="info-label">Firmware Version</span>
                                <span class="info-value">
                                    <c:out value="${device.firmwareVersion}"
                                           default="—"/>
                                </span>
                            </div>

                        </div>

                    </section>

                    <section class="detail-section">

                        <div class="detail-section-header">
                            Key Details
                        </div>

                        <div class="key-details-content">

                            <div class="key-details-item">
                                <span class="info-label">Device Public Key</span>
                                <span class="info-value key-value">
                                    <c:choose>
                                        <c:when test="${not empty device.publicKey}">
                                            Available
                                        </c:when>
                                        <c:otherwise>—</c:otherwise>
                                    </c:choose>
                                </span>
                            </div>

                            <div class="key-details-item">
                                <span class="info-label">QC Data</span>
                                <span class="info-value">
                                    <c:choose>
                                        <c:when test="${not empty device.qcData}">
                                            Available
                                        </c:when>
                                        <c:otherwise>—</c:otherwise>
                                    </c:choose>
                                </span>
                            </div>

                            <div class="key-details-item">
                                <span class="info-label">Binding Number</span>
                                <span class="info-value">
                                    <c:out value="${device.bindingNo}"/>
                                </span>
                            </div>

                            <div class="key-details-item">
                                <span class="info-label">Counter</span>
                                <span class="info-value">
                                    <c:out value="${device.signCounter}"/>
                                </span>
                            </div>

                            <div class="key-details-item">
                                <span class="info-label">Keygen Counter</span>
                                <span class="info-value">
                                    <c:out value="${device.keygenCounter}"/>
                                </span>
                            </div>

                        </div>

                    </section>

                </div>

                <!-- Provisioning Stages -->
                <section class="detail-section table-section">

                    <div class="detail-section-header">
                        Provisioning Stages
                    </div>

                    <div class="unavailable-message">
                        No provisioning stage history available.
                    </div>

                </section>

                <!-- Provisioning Events -->
                <section class="detail-section table-section">

                    <div class="detail-section-header">
                        Provisioning Events
                    </div>

                    <div class="unavailable-message">
                        No provisioning event history available.
                    </div>

                </section>

                <!-- Device Key Information -->
                <section class="detail-section table-section">

                    <div class="detail-section-header">
                        Device Key Information
                    </div>

                    <div class="key-data-content">

                        <div class="key-data-item">
                            <span class="info-label">Public Key</span>
                            <pre><c:out value="${device.publicKey}"
                                       default="—"/></pre>
                        </div>

                        <div class="key-data-item">
                            <span class="info-label">Vendor Attestation</span>
                            <pre><c:out value="${device.vendorAttestation}"
                                       default="—"/></pre>
                        </div>

                        <div class="key-data-item">
                            <span class="info-label">QC Data</span>
                            <pre><c:out value="${device.qcData}"
                                       default="—"/></pre>
                        </div>

                    </div>

                </section>

            </section>

        </main>
</section>

<script>

// User menu
function toggleUserMenu() {

    const menu = document.getElementById("logoutMenu");
    const button = document.querySelector(".user-chip");

    menu.hidden = !menu.hidden;

    button.setAttribute("aria-expanded", String(!menu.hidden));
}

// Close user menu when clicking outside
document.addEventListener("click", function(event) {

    const menu = document.getElementById("logoutMenu");
    const userMenu = document.querySelector(".user-menu");
    const button = document.querySelector(".user-chip");

    if (!userMenu.contains(event.target)) {

        menu.hidden = true;

        button.setAttribute("aria-expanded", "false");
    }

});

// Close user menu with Escape
document.addEventListener("keydown", function(event) {

    if (event.key === "Escape") {

        const menu = document.getElementById("logoutMenu");
        const button = document.querySelector(".user-chip");

        menu.hidden = true;

        button.setAttribute("aria-expanded", "false");
    }

});


document.querySelectorAll(".device-last-updated").forEach(function(element) {

    const rawDate = element.textContent.trim();
    const date = new Date(rawDate);

    if (isNaN(date.getTime())) return;

    element.textContent = formatIndiaDateTime(date);

});

// Same display format as server-formatted dates: "24 Nov 2026, 03:03 PM" (India time).
function formatIndiaDateTime(date) {
    const parts = {};

    new Intl.DateTimeFormat("en-US", {
        day: "2-digit",
        month: "short",
        year: "numeric",
        hour: "2-digit",
        minute: "2-digit",
        hour12: true,
        timeZone: "Asia/Kolkata"
    }).formatToParts(date).forEach(function(part) {
        parts[part.type] = part.value;
    });

    return parts.day + " " + parts.month + " " + parts.year + ", "
        + parts.hour + ":" + parts.minute + " " + (parts.dayPeriod || "").toUpperCase();
}

</script>

</body>
</html>
