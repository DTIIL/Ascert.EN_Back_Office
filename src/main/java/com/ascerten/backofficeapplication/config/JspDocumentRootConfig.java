package com.ascerten.backofficeapplication.config;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import org.springframework.boot.web.server.WebServerFactoryCustomizer;
import org.springframework.boot.web.server.servlet.ConfigurableServletWebServerFactory;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.io.File;
import java.net.URISyntaxException;
import java.net.URL;
import java.security.CodeSource;

/**
 * Spring Boot 4 uses only {@code ./src/main/webapp} as the JSP document root.
 * The IDE starts this module from the parent project directory, so that
 * relative directory is absent and every JSP forward returns 404.
 */
@Configuration
public class JspDocumentRootConfig {

    private static final Logger log = LoggerFactory.getLogger(JspDocumentRootConfig.class);

    @Bean
    public WebServerFactoryCustomizer<ConfigurableServletWebServerFactory> jspDocumentRootCustomizer() {
        return factory -> {
            File webapp = findWebappDirectory();
            if (webapp == null) {
                log.warn(
                        "JSP document root was not found. Pages under /WEB-INF/views will return 404.");
                return;
            }
            factory.setDocumentRoot(webapp);
            log.info("JSP document root: {}", webapp.getAbsolutePath());
        };
    }

    static File findWebappDirectory() {
        File fromClasses = search(codeSourceDirectory());
        if (fromClasses != null) {
            return fromClasses;
        }
        return search(new File("").getAbsoluteFile());
    }

    private static File codeSourceDirectory() {
        CodeSource codeSource = JspDocumentRootConfig.class.getProtectionDomain().getCodeSource();
        if (codeSource == null) {
            return null;
        }
        URL location = codeSource.getLocation();
        if (location == null) {
            return null;
        }
        try {
            File file = new File(location.toURI());
            return file.isDirectory() ? file : file.getParentFile();
        } catch (URISyntaxException ex) {
            return null;
        }
    }

    private static File search(File start) {
        File current = start;
        for (int i = 0; i < 8 && current != null; i++) {
            File webapp = new File(current, "src" + File.separator + "main" + File.separator + "webapp");
            File loginPage = new File(webapp, "WEB-INF" + File.separator + "views" + File.separator + "login.jsp");
            if (loginPage.isFile()) {
                return webapp;
            }
            current = current.getParentFile();
        }
        return null;
    }
}
