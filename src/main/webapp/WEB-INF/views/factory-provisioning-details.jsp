<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ include file="/WEB-INF/views/common/sessionValidation.jsp" %>
<!DOCTYPE html>
<html>
<head>
    <title>Factory Provisioning Details | Ascert.EN</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@700&family=Inter:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/globals.css?v=37">
</head>
<body>
<c:set var="life" value="${fn:toLowerCase(empty device.lifecycle ? '' : device.lifecycle)}"/>
<c:set var="stat" value="${fn:toLowerCase(empty device.status ? '' : device.status)}"/>
<c:set var="current" value="1"/>
<c:if test="${fn:contains(life, 'register')}"><c:set var="current" value="2"/></c:if>
<c:if test="${fn:contains(life, 'personal') or fn:contains(life, 'lock')}"><c:set var="current" value="3"/></c:if>
<c:if test="${stat eq 'paired'}"><c:set var="current" value="4"/></c:if>
<c:set var="failed" value="${fn:contains(stat, 'fail') or stat eq 'lost'}"/>

<section class="app-shell">
    <%@ include file="/WEB-INF/views/common/sidenav.jsp" %>
    <main class="app-content">
        <section class="fp-detail">
            <header class="fp-detail-bar">
                <div>
                    <nav class="fp-crumb" aria-label="Breadcrumb">
                        <a href="${pageContext.request.contextPath}/factoryprovising">Factory provisioning</a>
                        <span aria-hidden="true">&gt;</span>
                        <span><c:out value="${device.deviceId}"/></span>
                    </nav>
                    <h1><c:out value="${device.deviceId}"/></h1>
                    <p>SE <c:out value="${empty device.secureElementId ? '—' : device.secureElementId}"/> · <c:out value="${empty device.factoryId ? '—' : device.factoryId}"/></p>
                </div>
                <span class="fp-updated">Last updated <span class="device-last-updated"><c:out value="${empty device.updatedAt ? device.createdAt : device.updatedAt}" default="—"/></span></span>
            </header>

            <div class="fp-detail-grid">
                <article class="fp-card fp-stepper">
                    <h2>Provisioning stages</h2>
                    <ol>
                        <li class="${current gt 1 ? 'is-done' : (failed and current eq 1 ? 'is-failed' : 'is-current')}">
                            <span class="fp-node" aria-hidden="true">1</span>
                            <div>
                                <div class="fp-step-head">
                                    <strong>1 · Build and identify</strong>
                                    <em class="qdsd-pill ${current gt 1 ? 'is-success' : (failed and current eq 1 ? 'is-danger' : 'is-info')}"><i></i><c:out value="${current gt 1 ? 'Completed' : (failed and current eq 1 ? 'Failed' : 'In progress')}"/></em>
                                </div>
                                <p>
                                    <c:choose>
                                        <c:when test="${empty device.firmwareVersion}">Firmware version is not on file.</c:when>
                                        <c:otherwise>Firmware version <c:out value="${device.firmwareVersion}"/>.</c:otherwise>
                                    </c:choose>
                                </p>
                            </div>
                        </li>
                        <li class="${current gt 2 ? 'is-done' : (current lt 2 ? 'is-wait' : (failed ? 'is-failed' : 'is-current'))}">
                            <span class="fp-node" aria-hidden="true">2</span>
                            <div>
                                <div class="fp-step-head">
                                    <strong>2 · Register with the cloud</strong>
                                    <em class="qdsd-pill ${current gt 2 ? 'is-success' : (current lt 2 ? 'is-neutral' : (failed ? 'is-danger' : 'is-info'))}"><i></i><c:out value="${current gt 2 ? 'Completed' : (current lt 2 ? 'Pending' : (failed ? 'Failed' : 'In progress'))}"/></em>
                                </div>
                                <p>
                                    <c:choose>
                                        <c:when test="${not empty device.vendorAttestation}">Vendor attestation is on file.</c:when>
                                        <c:when test="${failed and current eq 2}">Vendor attestation did not verify.</c:when>
                                        <c:otherwise>Vendor attestation is not on file yet.</c:otherwise>
                                    </c:choose>
                                </p>
                            </div>
                        </li>
                        <li class="${current gt 3 ? 'is-done' : (current lt 3 ? 'is-wait' : (failed ? 'is-failed' : 'is-current'))}">
                            <span class="fp-node" aria-hidden="true">3</span>
                            <div>
                                <div class="fp-step-head">
                                    <strong>3 · Personalise and lock</strong>
                                    <em class="qdsd-pill ${current gt 3 ? 'is-success' : (current lt 3 ? 'is-neutral' : (failed ? 'is-danger' : 'is-info'))}"><i></i><c:out value="${current gt 3 ? 'Completed' : (current lt 3 ? 'Pending' : (failed ? 'Failed' : 'In progress'))}"/></em>
                                </div>
                                <p>Binding <c:out value="${device.bindingNo}" default="0"/> · Counter <c:out value="${device.signCounter}" default="0"/> · Keygen <c:out value="${device.keygenCounter}" default="0"/>.</p>
                            </div>
                        </li>
                    </ol>
                </article>

                <div class="fp-side">
                    <article class="fp-card">
                        <h2>Device</h2>
                        <dl>
                            <div><dt>Serial Number</dt><dd><c:out value="${device.deviceId}" default="—"/></dd></div>
                            <div><dt>Secure element</dt><dd><c:out value="${empty device.secureElementId ? '—' : device.secureElementId}"/></dd></div>
                            <div><dt>Factory</dt><dd><c:out value="${device.factoryId}" default="—"/></dd></div>
                            <div><dt>Device state</dt><dd><c:out value="${empty device.status ? device.lifecycle : device.status}" default="—"/></dd></div>
                            <div><dt>Lifecycle</dt><dd><c:out value="${device.lifecycle}" default="—"/></dd></div>
                            <div><dt>Firmware</dt><dd><c:out value="${device.firmwareVersion}" default="—"/></dd></div>
                        </dl>
                    </article>
                    <article class="fp-card">
                        <h2>Keys &amp; attestation</h2>
                        <dl>
                            <div>
                                <dt>Device public key</dt>
                                <dd>
                                    <c:choose>
                                        <c:when test="${not empty device.publicKey}">
                                            <span class="fp-key"><c:out value="${device.publicKey}"/></span>
                                            <button type="button" class="fp-copy" data-copy="<c:out value='${device.publicKey}'/>" aria-label="Copy public key">Copy</button>
                                        </c:when>
                                        <c:otherwise>—</c:otherwise>
                                    </c:choose>
                                </dd>
                            </div>
                            <div>
                                <dt>Attestation</dt>
                                <dd>
                                    <c:choose>
                                        <c:when test="${not empty device.vendorAttestation}">On file <em class="qdsd-pill is-success"><i></i>Verified</em></c:when>
                                        <c:when test="${failed}">Not verified <em class="qdsd-pill is-danger"><i></i>Failed</em></c:when>
                                        <c:otherwise>—</c:otherwise>
                                    </c:choose>
                                </dd>
                            </div>
                            <div><dt>QC data</dt><dd><c:out value="${empty device.qcData ? '—' : 'Available'}"/></dd></div>
                            <div><dt>Binding number</dt><dd><c:out value="${device.bindingNo}" default="0"/></dd></div>
                            <div><dt>Counter</dt><dd><c:out value="${device.signCounter}" default="0"/></dd></div>
                            <div><dt>Keygen counter</dt><dd><c:out value="${device.keygenCounter}" default="0"/></dd></div>
                        </dl>
                        <c:if test="${not empty device.vendorAttestation or not empty device.qcData}">
                            <div class="fp-raw">
                                <c:if test="${not empty device.vendorAttestation}"><pre><c:out value="${device.vendorAttestation}"/></pre></c:if>
                                <c:if test="${not empty device.qcData}"><pre><c:out value="${device.qcData}"/></pre></c:if>
                            </div>
                        </c:if>
                    </article>
                </div>
            </div>
        </section>
    </main>
</section>
<script>
    function toggleUserMenu() {
        const menu = document.getElementById("logoutMenu");
        if (menu) menu.hidden = !menu.hidden;
    }
    document.addEventListener("click", function(event) {
        const menu = document.getElementById("logoutMenu");
        const userMenu = document.querySelector(".user-menu");
        if (menu && userMenu && !userMenu.contains(event.target)) menu.hidden = true;
    });
    document.querySelectorAll(".device-last-updated").forEach(function(element) {
        const date = new Date(element.textContent.trim());
        if (isNaN(date.getTime())) return;
        const parts = {};
        new Intl.DateTimeFormat("en-US", {
            day: "2-digit", month: "short", year: "numeric",
            hour: "2-digit", minute: "2-digit", hour12: true, timeZone: "Asia/Kolkata"
        }).formatToParts(date).forEach(function(part) { parts[part.type] = part.value; });
        element.textContent = parts.day + " " + parts.month + " " + parts.year + ", "
            + parts.hour + ":" + parts.minute + " " + (parts.dayPeriod || "").toUpperCase();
    });
    document.querySelectorAll(".fp-copy").forEach(function(button) {
        button.addEventListener("click", function() {
            const value = button.getAttribute("data-copy") || "";
            if (navigator.clipboard) navigator.clipboard.writeText(value);
            button.textContent = "Copied";
        });
    });
</script>
</body>
</html>
