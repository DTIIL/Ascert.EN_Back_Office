package com.ascerten.backofficeapplication.service;

import com.ascerten.backofficeapplication.dto.ClientDevice;

import jakarta.servlet.http.HttpServletRequest;

import nl.basjes.parse.useragent.UserAgent;
import nl.basjes.parse.useragent.UserAgentAnalyzer;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.util.Enumeration;
import java.util.LinkedHashMap;
import java.util.Locale;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@Service
public class UserAgentParser {

    private static final int USER_AGENT_MAX_LENGTH = 512;

    private static final String UNKNOWN = "Unknown";

    private static final Pattern WINDOWS_NT = Pattern.compile(
            "(?i)Windows NT ([0-9]+(?:\\.[0-9]+){0,2})");

    private static final Pattern ANDROID = Pattern.compile(
            "(?i)Android ([0-9]+(?:\\.[0-9]+){0,2})");

    private static final Pattern IOS = Pattern.compile(
            "(?i)(?:CPU (?:iPhone )?OS|iPhone OS) ([0-9]+(?:_[0-9]+){0,2})");

    private static final Pattern MAC_OS = Pattern.compile(
            "(?i)Mac OS X ([0-9]+(?:_[0-9]+){0,2})");

    private static final Pattern CHROME_OS = Pattern.compile(
            "(?i)CrOS \\S+ ([0-9]+(?:\\.[0-9]+){0,2})");

    private static final Logger log = LoggerFactory.getLogger(UserAgentParser.class);

    private final UserAgentAnalyzer userAgentAnalyzer;

    public UserAgentParser(UserAgentAnalyzer userAgentAnalyzer) {
        this.userAgentAnalyzer = userAgentAnalyzer;
    }

    public ClientDevice parse(HttpServletRequest request) {
        String userAgent = sanitize(request.getHeader("User-Agent"), USER_AGENT_MAX_LENGTH);

        if (userAgent == null) {
            return ClientDevice.unknown(null);
        }

        ClientDevice parsed = ClientDevice.unknown(userAgent);

        try {
            UserAgent agent = userAgentAnalyzer.parse(clientHeaders(request, userAgent));
            parsed = new ClientDevice(
                    userAgent,
                    field(agent, UserAgent.AGENT_NAME, 50),
                    field(agent, UserAgent.AGENT_VERSION, 30),
                    field(agent, UserAgent.OPERATING_SYSTEM_NAME, 50),
                    field(agent, UserAgent.OPERATING_SYSTEM_VERSION, 30),
                    field(agent, UserAgent.DEVICE_CLASS, 32)
            );
        } catch (RuntimeException exception) {
            log.warn("User-Agent could not be parsed. Header tokens will be used instead.");
        }

        return fillFromHeader(userAgent, parsed);
    }

    ClientDevice fillFromHeader(String userAgent, ClientDevice parsed) {
        String browserName = parsed.browserName();
        String browserVersion = fullerVersion(
                parsed.browserVersion(),
                productVersion(userAgent, versionToken(browserName))
        );
        String osName = known(parsed.osName()) ? parsed.osName() : osNameFromHeader(userAgent);
        String osVersion = known(parsed.osVersion())
                ? parsed.osVersion()
                : limit(osVersionFromHeader(userAgent), 30);
        String deviceType = known(parsed.deviceType())
                ? parsed.deviceType()
                : deviceTypeFromHeader(userAgent);

        return new ClientDevice(
                userAgent,
                browserName,
                browserVersion,
                osName,
                osVersion,
                deviceType
        );
    }

    private String field(UserAgent agent, String fieldName, int maxLength) {
        String value = agent.getValue(fieldName);

        if (value == null
                || value.isBlank()
                || "??".equals(value)
                || "???".equals(value)
                || "unknown".equalsIgnoreCase(value)) {
            return "Unknown";
        }

        String cleaned = sanitize(value, maxLength);
        return cleaned == null ? "Unknown" : cleaned;
    }

    private String sanitize(String value, int maxLength) {
        if (value == null) {
            return null;
        }

        String cleaned = value.replaceAll("\\p{Cntrl}", "").trim();

        if (cleaned.isEmpty()) {
            return null;
        }

        if (cleaned.length() <= maxLength) {
            return cleaned;
        }

        return cleaned.substring(0, maxLength);
    }

    private Map<String, String> clientHeaders(HttpServletRequest request, String userAgent) {
        Map<String, String> headers = new LinkedHashMap<>();
        headers.put("User-Agent", userAgent);

        Enumeration<String> names = request.getHeaderNames();
        if (names == null) {
            return headers;
        }

        while (names.hasMoreElements()) {
            String name = names.nextElement();
            if (name != null && name.toLowerCase(Locale.ROOT).startsWith("sec-ch-ua")) {
                String value = sanitize(request.getHeader(name), USER_AGENT_MAX_LENGTH);
                if (value != null) {
                    headers.put(name, value);
                }
            }
        }

        return headers;
    }

    private String osVersionFromHeader(String userAgent) {
        String windows = group(WINDOWS_NT, userAgent);
        if (windows != null) {
            return windows;
        }

        String android = group(ANDROID, userAgent);
        if (android != null) {
            return android;
        }

        String ios = group(IOS, userAgent);
        if (ios != null) {
            return ios.replace('_', '.');
        }

        String mac = group(MAC_OS, userAgent);
        if (mac != null) {
            return mac.replace('_', '.');
        }

        String chromeOs = group(CHROME_OS, userAgent);
        if (chromeOs != null) {
            return chromeOs;
        }

        return UNKNOWN;
    }

    private String osNameFromHeader(String userAgent) {
        String lower = userAgent.toLowerCase(Locale.ROOT);

        if (lower.contains("windows nt")) {
            return "Windows NT";
        }
        if (lower.contains("android")) {
            return "Android";
        }
        if (lower.contains("iphone") || lower.contains("ipad") || lower.contains("cpu os")) {
            return "iOS";
        }
        if (lower.contains("mac os x")) {
            return "Mac OS X";
        }
        if (lower.contains("cros")) {
            return "Chrome OS";
        }
        if (lower.contains("linux")) {
            return "Linux";
        }

        return UNKNOWN;
    }

    private String deviceTypeFromHeader(String userAgent) {
        String lower = userAgent.toLowerCase(Locale.ROOT);

        if (lower.contains("ipad") || lower.contains("tablet")) {
            return "Tablet";
        }
        if (lower.contains("mobile") || lower.contains("iphone")) {
            return "Mobile";
        }
        if (lower.contains("windows") || lower.contains("macintosh")
                || lower.contains("mac os x") || lower.contains("linux")
                || lower.contains("cros")) {
            return "Desktop";
        }

        return UNKNOWN;
    }

    private String versionToken(String browserName) {
        if (!known(browserName)) {
            return null;
        }

        return switch (browserName.toLowerCase(Locale.ROOT)) {
            case "chrome" -> "Chrome";
            case "edge" -> "Edg";
            case "firefox" -> "Firefox";
            case "safari" -> "Version";
            case "opera" -> "OPR";
            case "samsungbrowser", "samsung internet" -> "SamsungBrowser";
            default -> browserName;
        };
    }

    private String productVersion(String userAgent, String token) {
        if (token == null || token.isBlank()) {
            return null;
        }

        Matcher matcher = Pattern.compile(
                "(?i)(^|[\\s;(])" + Pattern.quote(token) + "/([0-9]+(?:\\.[0-9]+){0,3})"
        ).matcher(userAgent);

        if (!matcher.find()) {
            return null;
        }

        return limit(matcher.group(2), 30);
    }

    private String fullerVersion(String parsedVersion, String headerVersion) {
        if (!known(headerVersion)) {
            return parsedVersion;
        }
        if (!known(parsedVersion) || headerVersion.startsWith(parsedVersion + ".")) {
            return headerVersion;
        }
        return parsedVersion;
    }

    private boolean known(String value) {
        return value != null && !value.isBlank() && !UNKNOWN.equalsIgnoreCase(value);
    }

    private String group(Pattern pattern, String userAgent) {
        Matcher matcher = pattern.matcher(userAgent);
        if (!matcher.find()) {
            return null;
        }
        return matcher.group(1);
    }

    private String limit(String value, int maxLength) {
        return sanitize(value, maxLength);
    }
}
