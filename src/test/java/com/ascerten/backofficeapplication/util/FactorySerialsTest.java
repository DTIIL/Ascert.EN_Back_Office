package com.ascerten.backofficeapplication.util;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import org.junit.jupiter.api.Test;

class FactorySerialsTest {

    @Test
    void publishedChecksumExamplesMatchTheFactoryApi() {
        assertEquals('7', FactorySerials.checkDigit("0071200042"));
        assertEquals("DT00712000427", FactorySerials.generate("007", "12", 42));
        assertEquals("DT00712000435", FactorySerials.generate("007", "12", 43));
        assertEquals("DT00712000443", FactorySerials.generate("007", "12", 44));
        assertEquals("DT00712000460", FactorySerials.generate("007", "12", 46));
        assertEquals("DT00712000550", FactorySerials.generate("007", "12", 55));
    }

    @Test
    void firstBackOfficeLotUsesBatch101Vendor12AndRunningNumbers() {
        String first = FactorySerials.generate("101", "12", 1);
        String tenth = FactorySerials.generate("101", "12", 10);
        assertEquals(13, first.length());
        assertTrue(first.startsWith("DT1011200001"));
        assertTrue(tenth.startsWith("DT1011200010"));
        assertTrue(FactorySerials.isValid(first, "101"));
        assertTrue(FactorySerials.isValid(tenth, "101"));
        assertEquals("00001", FactorySerials.runningNumber(first));
        assertEquals("12", FactorySerials.vendorCode(first));
        assertEquals("DT10112000016", first);
        assertEquals("DT10112000104", tenth);
        assertEquals("DT10212000010", FactorySerials.generate("102", "12", 1));
        assertEquals("DT10212000108", FactorySerials.generate("102", "12", 10));
    }

    @Test
    void validationRejectsBadCheckDigitPrefixAndBatch() {
        assertTrue(FactorySerials.isValid("DT00712000427", "007"));
        assertFalse(FactorySerials.isValid("DT00712000428", "007"));
        assertFalse(FactorySerials.isValid("DT00712000427", "008"));
        assertFalse(FactorySerials.isValid("dt00712000427", "007"));
        assertFalse(FactorySerials.isValid("DT0071200042", null));
        assertThrows(IllegalArgumentException.class, () -> FactorySerials.checkDigit("007120004"));
        assertThrows(IllegalArgumentException.class, () -> FactorySerials.generate("101", "12", 0));
    }
}
