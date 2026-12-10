package org.opencadc.skaha.session;

import ca.nrc.cadc.util.StringUtil;
import io.fabric8.kubernetes.api.model.Quantity;
import java.math.BigDecimal;
import java.util.regex.Pattern;

record Scratch(String quantity) {
    private static final Pattern QUANTITY = Pattern.compile(
            "^[+-]?(([0-9]+(\\.[0-9]*)?)|(\\.[0-9]+))([eE][+-]?[0-9]+)?(Ki|Mi|Gi|Ti|Pi|Ei|[numkMGTPE])?$");

    static Scratch fromRequest(final String raw) {
        if (!StringUtil.hasText(raw)) {
            return null;
        }
        final String trimmed = raw.trim();
        try {
            if (!QUANTITY.matcher(trimmed).matches()) {
                throw new IllegalArgumentException();
            }
            final BigDecimal amount = new Quantity(trimmed).getNumericalAmount();
            if (amount == null || amount.signum() <= 0) {
                throw new IllegalArgumentException();
            }
        } catch (RuntimeException invalid) {
            throw new IllegalArgumentException("Invalid value for 'scratch': " + raw, invalid);
        }
        return new Scratch(trimmed);
    }
}
