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
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/globals.css?v=57">
</head>
<body>
<c:set var="life" value="${fn:toLowerCase(empty device.lifecycle ? '' : device.lifecycle)}"/>
<c:set var="stat" value="${fn:toLowerCase(empty device.status ? '' : device.status)}"/>
<c:set var="failText" value="${fn:toLowerCase(empty device.failureReason ? '' : device.failureReason)} ${fn:toLowerCase(empty device.failureOutcome ? '' : device.failureOutcome)}"/>
<c:set var="failed" value="${fn:contains(stat, 'fail') or stat eq 'lost' or not empty device.failureReason or not empty device.failureOutcome}"/>
<c:set var="complete" value="${not failed and (life eq 'ready' or stat eq 'paired')}"/>
<c:set var="current" value="1"/>
<c:if test="${life eq 'bound' or fn:contains(life, 'register')}"><c:set var="current" value="2"/></c:if>
<c:if test="${life eq 'ready' or life eq 'active' or fn:contains(life, 'personal') or fn:contains(life, 'lock') or stat eq 'paired' or stat eq 'personalising'}"><c:set var="current" value="3"/></c:if>
<c:set var="failStage" value="${current}"/>
<c:if test="${fn:contains(failText, 'attest')}"><c:set var="failStage" value="2"/></c:if>
<c:set var="stage1" value="${complete or current gt 1 or (failed and failStage gt 1) ? 'done' : (failed and failStage eq 1 ? 'failed' : 'current')}"/>
<c:set var="stage2" value="${complete or current gt 2 or (failed and failStage gt 2) ? 'done' : (failed and failStage eq 2 ? 'failed' : (current eq 2 and not failed ? 'current' : 'pending'))}"/>
<c:set var="stage3" value="${complete ? 'done' : (failed and failStage eq 3 ? 'failed' : (current eq 3 and not failed ? 'current' : 'pending'))}"/>
<c:set var="attestOk" value="${device.attestVerified eq true or (not empty device.vendorAttestation and not failed)}"/>
<c:set var="when1" value="${device.createdAt}"/>
<c:set var="whenLater" value="${empty device.updatedAt ? device.createdAt : device.updatedAt}"/>
<c:set var="deviceState" value="${life eq 'unassigned' ? 'Unassigned' : (empty device.status ? '—' : device.status)}"/>

<section class="app-shell">
    <%@ include file="/WEB-INF/views/common/sidenav.jsp" %>
    <main class="app-content">
        <section class="fp-detail">
            <header class="fp-detail-bar">
                <div>
                    <nav class="fp-crumb" aria-label="Breadcrumb">
                        <a href="${pageContext.request.contextPath}/factoryprovising">Factory provisioning</a>
                        <span aria-hidden="true">›</span>
                        <span><c:out value="${device.deviceId}"/></span>
                    </nav>
                    <h1><c:out value="${device.deviceId}"/></h1>
                </div>
                <span class="fp-updated">Last updated <span class="fp-when" data-time="${whenLater}"><c:out value="${whenLater}" default="—"/></span></span>
            </header>

            <div class="fp-detail-grid">
                <article class="fp-card fp-stepper">
                    <h2>Provisioning stages</h2>
                    <ol>
                        <li class="is-${stage1}">
                            <span class="fp-rail" aria-hidden="true">
                                <span class="fp-node"><c:if test="${stage1 eq 'done'}"><svg viewBox="0 0 18 18"><path d="M4 9.2 7.2 12.4 14 5.6"/></svg></c:if><c:if test="${stage1 eq 'failed'}"><svg viewBox="0 0 18 18"><path d="M5 5 13 13M13 5 5 13"/></svg></c:if><c:if test="${stage1 ne 'done' and stage1 ne 'failed'}">1</c:if></span>
                            </span>
                            <div class="fp-stage-body">
                                <div class="fp-step-head">
                                    <strong>1 · Build and identify</strong>
                                    <span class="qdsd-pill ${stage1 eq 'done' ? 'is-success' : (stage1 eq 'failed' ? 'is-danger' : (stage1 eq 'pending' ? 'is-neutral' : 'is-info'))}"><i></i><c:out value="${stage1 eq 'done' ? 'Completed' : (stage1 eq 'failed' ? 'Failed' : (stage1 eq 'pending' ? 'Pending' : 'In progress'))}"/></span>
                                    <span class="fp-when" data-time="${stage1 eq 'pending' ? '' : when1}"><c:out value="${stage1 eq 'pending' ? 'Not started' : when1}" default="—"/></span>
                                </div>
                                <p class="fp-summary">
                                    <c:choose>
                                        <c:when test="${stage1 eq 'failed'}">Build and identify did not complete. Check the device before re-running the stage.</c:when>
                                        <c:when test="${stage1 eq 'pending'}">Starts when the device is presented at the factory.</c:when>
                                        <c:when test="${not empty device.firmwareVersion and not empty device.publicKey}">Firmware loaded, debug ports locked. Key pair generated.</c:when>
                                        <c:otherwise>Build and identify is recorded for this device.</c:otherwise>
                                    </c:choose>
                                </p>
                                <c:if test="${stage1 ne 'pending'}">
                                    <div class="fp-events">
                                        <div class="fp-event ${stage1 eq 'failed' and empty device.firmwareVersion ? 'is-fail' : ''}">
                                            <span class="fp-event-time" data-time="${when1}">—</span>
                                            <span class="fp-event-icon" aria-hidden="true"></span>
                                            <strong>Load signed firmware</strong>
                                            <span><c:choose><c:when test="${not empty device.firmwareVersion}">Firmware version <c:out value="${device.firmwareVersion}"/> loaded.</c:when><c:otherwise>Firmware version is not on file.</c:otherwise></c:choose></span>
                                        </div>
                                        <div class="fp-event">
                                            <span class="fp-event-time" data-time="${when1}">—</span>
                                            <span class="fp-event-icon" aria-hidden="true"></span>
                                            <strong>Lock debug ports</strong>
                                            <span><c:out value="${stage1 eq 'done' or stage1 eq 'current' ? 'Debug ports locked.' : 'Debug ports were not locked.'}"/></span>
                                        </div>
                                        <div class="fp-event ${empty device.publicKey and stage1 eq 'failed' ? 'is-fail' : ''}">
                                            <span class="fp-event-time" data-time="${when1}">—</span>
                                            <span class="fp-event-icon" aria-hidden="true"></span>
                                            <strong>Generate device key pair</strong>
                                            <span><c:out value="${not empty device.publicKey ? 'Key pair generated in SE.' : 'Device key pair is not on file.'}"/></span>
                                        </div>
                                    </div>
                                </c:if>
                            </div>
                        </li>

                        <li class="is-${stage2}">
                            <span class="fp-rail" aria-hidden="true">
                                <span class="fp-node"><c:if test="${stage2 eq 'done'}"><svg viewBox="0 0 18 18"><path d="M4 9.2 7.2 12.4 14 5.6"/></svg></c:if><c:if test="${stage2 eq 'failed'}"><svg viewBox="0 0 18 18"><path d="M5 5 13 13M13 5 5 13"/></svg></c:if><c:if test="${stage2 ne 'done' and stage2 ne 'failed'}">2</c:if></span>
                            </span>
                            <div class="fp-stage-body">
                                <div class="fp-step-head">
                                    <strong>2 · Register with the cloud</strong>
                                    <span class="qdsd-pill ${stage2 eq 'done' ? 'is-success' : (stage2 eq 'failed' ? 'is-danger' : (stage2 eq 'pending' ? 'is-neutral' : 'is-info'))}"><i></i><c:out value="${stage2 eq 'done' ? 'Completed' : (stage2 eq 'failed' ? 'Failed' : (stage2 eq 'pending' ? 'Pending' : 'In progress'))}"/></span>
                                    <span class="fp-when" data-time="${stage2 eq 'pending' ? '' : whenLater}"><c:out value="${stage2 eq 'pending' ? 'Not started' : whenLater}" default="—"/></span>
                                </div>
                                <p class="fp-summary">
                                    <c:choose>
                                        <c:when test="${stage2 eq 'failed'}">
                                            <c:choose>
                                                <c:when test="${not empty device.failureReason}"><c:out value="${device.failureReason}"/></c:when>
                                                <c:otherwise>Vendor attestation did not verify. Check this SE batch with the vendor before re-running the stage.</c:otherwise>
                                            </c:choose>
                                        </c:when>
                                        <c:when test="${stage2 eq 'pending'}">Starts after Build and identify completes.</c:when>
                                        <c:when test="${attestOk}">Registered over factory mTLS. Vendor attestation verified. Device certificate issued.</c:when>
                                        <c:otherwise>Registration is recorded. Vendor attestation is not on file.</c:otherwise>
                                    </c:choose>
                                </p>
                                <c:if test="${stage2 ne 'pending'}">
                                    <div class="fp-events">
                                        <div class="fp-event">
                                            <span class="fp-event-time" data-time="${whenLater}">—</span>
                                            <span class="fp-event-icon" aria-hidden="true"></span>
                                            <strong>Register device</strong>
                                            <span>Registered over factory mTLS.</span>
                                        </div>
                                        <div class="fp-event ${stage2 eq 'failed' ? 'is-fail' : ''}">
                                            <span class="fp-event-time" data-time="${whenLater}">—</span>
                                            <span class="fp-event-icon" aria-hidden="true"></span>
                                            <strong>Verify vendor attestation</strong>
                                            <span>
                                                <c:choose>
                                                    <c:when test="${stage2 eq 'failed' and not empty device.failureOutcome}"><c:out value="${device.failureOutcome}"/> · <c:out value="${empty device.failureReason ? 'Signature did not match the vendor root.' : device.failureReason}"/></c:when>
                                                    <c:when test="${stage2 eq 'failed'}"><c:out value="${empty device.failureReason ? 'Signature did not match the vendor root.' : device.failureReason}"/></c:when>
                                                    <c:when test="${attestOk}">Attestation verified.</c:when>
                                                    <c:otherwise>Vendor attestation is not on file.</c:otherwise>
                                                </c:choose>
                                            </span>
                                        </div>
                                        <c:if test="${stage2 ne 'failed'}">
                                            <div class="fp-event">
                                                <span class="fp-event-time" data-time="${whenLater}">—</span>
                                                <span class="fp-event-icon" aria-hidden="true"></span>
                                                <strong>Issue device certificate</strong>
                                                <span><c:out value="${not empty device.deviceCertHash or stage2 eq 'done' ? 'Device certificate issued.' : 'Device certificate is not on file yet.'}"/></span>
                                            </div>
                                        </c:if>
                                    </div>
                                </c:if>
                            </div>
                        </li>

                        <li class="is-${stage3}">
                            <span class="fp-rail" aria-hidden="true">
                                <span class="fp-node"><c:if test="${stage3 eq 'done'}"><svg viewBox="0 0 18 18"><path d="M4 9.2 7.2 12.4 14 5.6"/></svg></c:if><c:if test="${stage3 eq 'failed'}"><svg viewBox="0 0 18 18"><path d="M5 5 13 13M13 5 5 13"/></svg></c:if><c:if test="${stage3 ne 'done' and stage3 ne 'failed'}">3</c:if></span>
                            </span>
                            <div class="fp-stage-body">
                                <div class="fp-step-head">
                                    <strong>3 · Personalise and lock</strong>
                                    <span class="qdsd-pill ${stage3 eq 'done' ? 'is-success' : (stage3 eq 'failed' ? 'is-danger' : (stage3 eq 'pending' ? 'is-neutral' : 'is-info'))}"><i></i><c:out value="${stage3 eq 'done' ? 'Completed' : (stage3 eq 'failed' ? 'Failed' : (stage3 eq 'pending' ? 'Pending' : 'In progress'))}"/></span>
                                    <span class="fp-when" data-time="${stage3 eq 'pending' ? '' : whenLater}"><c:out value="${stage3 eq 'pending' ? 'Not started' : whenLater}" default="—"/></span>
                                </div>
                                <p class="fp-summary">
                                    <c:choose>
                                        <c:when test="${stage3 eq 'failed'}">Personalise and lock did not complete. Check the device before re-running the stage.</c:when>
                                        <c:when test="${stage3 eq 'pending'}">Starts after Register with the cloud completes.</c:when>
                                        <c:otherwise>Device certificate and DTI command key written. Counters initialised and device locked.</c:otherwise>
                                    </c:choose>
                                </p>
                                <c:if test="${stage3 ne 'pending'}">
                                    <div class="fp-events">
                                        <div class="fp-event">
                                            <span class="fp-event-time" data-time="${whenLater}">—</span>
                                            <span class="fp-event-icon" aria-hidden="true"></span>
                                            <strong>Write device certificate</strong>
                                            <span>Written to SE.</span>
                                        </div>
                                        <div class="fp-event">
                                            <span class="fp-event-time" data-time="${whenLater}">—</span>
                                            <span class="fp-event-icon" aria-hidden="true"></span>
                                            <strong>Write DTI command key</strong>
                                            <span>Written to SE.</span>
                                        </div>
                                        <div class="fp-event ${stage3 eq 'failed' ? 'is-fail' : ''}">
                                            <span class="fp-event-time" data-time="${whenLater}">—</span>
                                            <span class="fp-event-icon" aria-hidden="true"></span>
                                            <strong>Initialise counters and lock</strong>
                                            <span>Binding <c:out value="${device.bindingNo}" default="0"/>, counter <c:out value="${device.signCounter}" default="0"/>, keygen <c:out value="${device.keygenCounter}" default="0"/>.</span>
                                        </div>
                                    </div>
                                </c:if>
                            </div>
                        </li>
                    </ol>
                </article>

                <div class="fp-side">
                    <article class="fp-card">
                        <h2>Device</h2>
                        <dl>
                            <div><dt>Serial Number</dt><dd><c:out value="${device.deviceId}" default="—"/></dd></div>
                            <div><dt>Factory serial</dt><dd><c:out value="${empty device.serialNumber ? '—' : device.serialNumber}"/></dd></div>
                            <div><dt>Factory</dt><dd><c:out value="${device.factoryId}" default="—"/></dd></div>
                            <div><dt>Device state</dt><dd><c:out value="${deviceState}"/></dd></div>
                        </dl>
                    </article>
                    <article class="fp-card">
                        <h2>Keys &amp; attestation</h2>
                        <dl>
                            <div>
                                <dt>Device public key</dt>
                                <dd class="fp-key-cell">
                                    <c:choose>
                                        <c:when test="${not empty device.publicKeyLabel}">
                                            <span class="fp-key"><c:out value="${device.publicKeyLabel}"/></span>
                                            <button type="button" class="fp-copy" data-copy="<c:out value='${device.publicKey}'/>" aria-label="Copy public key">
                                                <svg viewBox="0 0 16 16" aria-hidden="true"><rect x="5.5" y="5.5" width="7" height="7" rx="1.2"/><path d="M3.5 10.5V4.2A1.2 1.2 0 0 1 4.7 3h6.3"/></svg>
                                            </button>
                                        </c:when>
                                        <c:otherwise>—</c:otherwise>
                                    </c:choose>
                                </dd>
                            </div>
                            <div>
                                <dt>Attestation</dt>
                                <dd class="fp-attest">
                                    <c:choose>
                                        <c:when test="${failed}"><span class="qdsd-pill is-danger"><i></i>Failed</span></c:when>
                                        <c:when test="${attestOk}"><span class="qdsd-pill is-success"><i></i>Verified</span></c:when>
                                        <c:otherwise>—</c:otherwise>
                                    </c:choose>
                                </dd>
                            </div>
                            <div><dt>QC data</dt><dd><c:out value="${empty device.qcData ? '—' : 'Available'}"/></dd></div>
                            <div><dt>Binding number</dt><dd><c:out value="${device.bindingNo}" default="0"/></dd></div>
                            <div><dt>Counter</dt><dd><c:out value="${device.signCounter}" default="0"/></dd></div>
                            <div><dt>Keygen counter</dt><dd><c:out value="${device.keygenCounter}" default="0"/></dd></div>
                        </dl>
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
    function formatStamp(value, timeOnly) {
        const date = new Date(value);
        if (!value || isNaN(date.getTime())) return value || "—";
        const parts = {};
        new Intl.DateTimeFormat("en-US", {
            day: "2-digit", month: "short", year: "numeric",
            hour: "2-digit", minute: "2-digit", hour12: true, timeZone: "Asia/Kolkata"
        }).formatToParts(date).forEach(function(part) { parts[part.type] = part.value; });
        const time = parts.hour + ":" + parts.minute + " " + (parts.dayPeriod || "").toUpperCase();
        return timeOnly ? time : parts.day + " " + parts.month + " " + parts.year + ", " + time;
    }
    document.querySelectorAll(".fp-when").forEach(function(element) {
        const value = element.getAttribute("data-time");
        if (value) element.textContent = formatStamp(value, false);
    });
    document.querySelectorAll(".fp-event-time").forEach(function(element) {
        element.textContent = formatStamp(element.getAttribute("data-time"), true);
    });
    document.querySelectorAll(".fp-copy").forEach(function(button) {
        button.addEventListener("click", function() {
            const value = button.getAttribute("data-copy") || "";
            if (navigator.clipboard) navigator.clipboard.writeText(value);
            button.setAttribute("aria-label", "Public key copied");
        });
    });
</script>
</body>
</html>
