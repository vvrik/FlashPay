package wraithen.flashpay.m7md.other;

import java.util.HashSet;
import java.util.Random;
import java.util.Set;
import java.util.function.Predicate;

public final class Helper {

    private static final char[] CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789".toCharArray();
    private static final Set<String> sets = new HashSet<>();
    private static final int SIZE_PER_CELL = 6, TOTAL_CELLS = 3;

    private Helper() { //no instance (:
    }

    public static String generateCheque() {
        Random random = new Random();
        StringBuilder builder = new StringBuilder();
        for(int i = 0; i <= TOTAL_CELLS; i++) {
            for (int y = 0; y < SIZE_PER_CELL; y++)
                builder.append(CHARS[random.nextInt(CHARS.length)]);
            if(i != TOTAL_CELLS)
                builder.append('-');
        }
        if(sets.contains(builder.toString()))
            return generateCheque(); //again
        else
            sets.add(builder.toString());
//        Main.getLogger().info("GENERATED CHEQUE: %s".formatted(builder.toString()));
        return builder.toString();
    }

    public static boolean test(Predicate<String> predicate, final String t) {
        return predicate.test(t);
    }

    public static boolean startWith(String s, String... strings) {
        return test(b -> {
           for(final var a : strings)
               if(s.startsWith(a))
                   return true;
           return false;
        }, s);
    }

    public static Set<String> getCheques() {
        return sets;
    }

}
