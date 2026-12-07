package wraithen.flashpay.m7md.entities;

public enum EditType {

    FIRST_NAME,
    LAST_NAME,
    EMAIL,
    PHONE,
    PASSWORD
    ;

    public static EditType fromString(final String s) {
        var x = values();
        for(var z : x)
            if(z.name().equalsIgnoreCase(s))
                return z;
        return null;
    }

}
