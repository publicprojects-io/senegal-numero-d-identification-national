package io.publicprojects.senegal_numero_d_identification_national;

/**
 * Thrown by {@link SenegalNumeroDIdentificationNational#parse(String)} for a value that {@link SenegalNumeroDIdentificationNational#validate(String)}
 * rejects. Its {@link #kind()} names the rule broken and its message is that rule's
 * {@link ErrorKind#description()}; neither contains any part of the input, so it is safe to log.
 */
public final class IdentifierException extends IllegalArgumentException {
    private static final long serialVersionUID = 1L;

    /** The rule the value broke. */
    private final ErrorKind kind;

    /**
     * Makes the exception for one rule.
     *
     * @param kind the rule the value broke
     */
    public IdentifierException(ErrorKind kind) {
        super(kind.description());
        this.kind = kind;
    }

    /**
     * The rule the value broke.
     *
     * @return the rule
     */
    public ErrorKind kind() {
        return kind;
    }
}
