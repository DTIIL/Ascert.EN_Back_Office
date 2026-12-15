package com.ascerten.backofficeapplication.config;

import com.ascerten.backofficeapplication.util.PiiMasking;

import org.springframework.stereotype.Component;

/**
 * Exposes {@link PiiMasking} to JSP as {@code ${pii.email(...)}}, etc.
 */
@Component("pii")
public class PiiMaskingBean {

    public String email(String value) {
        return PiiMasking.email(value);
    }

    public String mobile(Object value) {
        if (value == null) {
            return null;
        }
        if (value instanceof Long number) {
            return PiiMasking.mobile(number);
        }
        return PiiMasking.mobile(String.valueOf(value));
    }

    public String name(String value) {
        return PiiMasking.name(value);
    }
}
