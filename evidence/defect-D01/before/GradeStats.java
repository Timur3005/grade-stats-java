import java.io.BufferedReader;
import java.io.IOException;
import java.math.BigDecimal;
import java.math.BigInteger;
import java.math.RoundingMode;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.InvalidPathException;
import java.nio.file.Path;

public final class GradeStats {
    public static void main(String[] args) {
        System.exit(run(args));
    }

    private static int run(String[] args) {
        if (args.length != 1) {
            return fail("USAGE");
        }

        BigInteger sum = BigInteger.ZERO;
        BigInteger count = BigInteger.ZERO;
        BigInteger lineNumber = BigInteger.ONE;
        int min = 5;
        int max = 1;

        try (BufferedReader reader = openFile(args[0])) {
            if (!"Имя;Оценка".equals(reader.readLine())) {
                throw new FormatException("HEADER");
            }

            String line;
            while ((line = reader.readLine()) != null) {
                lineNumber = lineNumber.add(BigInteger.ONE);
                if (line.isBlank()) {
                    continue;
                }

                int grade = parseGrade(line, lineNumber);
                sum = sum.add(BigInteger.valueOf(grade));
                count = count.add(BigInteger.ONE);
                min = Math.min(min, grade);
                max = Math.max(max, grade);
            }
        } catch (FormatException e) {
            return fail(e.getMessage());
        } catch (IOException | InvalidPathException | SecurityException e) {
            return fail("FILE");
        }

        if (count.signum() == 0) {
            return fail("EMPTY");
        }

        BigDecimal average = new BigDecimal(sum)
                .divide(new BigDecimal(count), 2, RoundingMode.HALF_DOWN);
        System.out.println("AVG=" + average.toPlainString());
        System.out.println("MIN=" + min);
        System.out.println("MAX=" + max);
        return 0;
    }

    private static BufferedReader openFile(String argument) throws IOException {
        Path path = Path.of(argument);
        if (Files.isDirectory(path)) {
            throw new IOException("Input path is a directory");
        }
        return Files.newBufferedReader(path, StandardCharsets.UTF_8);
    }

    private static int parseGrade(String line, BigInteger lineNumber)
            throws FormatException {
        int separator = line.indexOf(';');
        if (separator < 0 || separator != line.lastIndexOf(';')) {
            throw new FormatException("ROW " + lineNumber);
        }

        String name = line.substring(0, separator).strip();
        String grade = line.substring(separator + 1).strip();
        if (name.isEmpty() || name.indexOf('"') >= 0 || grade.length() != 1) {
            throw new FormatException("ROW " + lineNumber);
        }

        char digit = grade.charAt(0);
        if (digit < '1' || digit > '5') {
            throw new FormatException("ROW " + lineNumber);
        }
        return digit - '0';
    }

    private static int fail(String reason) {
        System.err.println("ERROR " + reason);
        return 2;
    }

    private static final class FormatException extends Exception {
        private FormatException(String reason) {
            super(reason);
        }
    }
}
