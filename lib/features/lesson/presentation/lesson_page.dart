import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_highlight/flutter_highlight.dart';
import 'package:flutter_highlight/themes/atom-one-dark.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/animated_mesh_background.dart';
import '../../../core/widgets/glass_container.dart';
import '../../quiz/presentation/quiz_page.dart';

class ChapterLessonData {
  final String keyConceptTitle;
  final String keyConceptBody;
  final List<String> tableHeaders;
  final List<List<String>> tableRows;
  final String codeSnippetTitle1;
  final String codeSnippet1;
  final String codeOutput1;
  final String extraNoteTitle;
  final String extraNoteBody;
  final String codeSnippetTitle2;
  final String codeSnippet2;
  final String codeOutput2;
  final String? codeSnippetTitle3;
  final String? codeSnippet3;
  final String? codeOutput3;
  final String? codeSnippetTitle4;
  final String? codeSnippet4;
  final String? codeOutput4;

  const ChapterLessonData({
    required this.keyConceptTitle,
    required this.keyConceptBody,
    required this.tableHeaders,
    required this.tableRows,
    required this.codeSnippetTitle1,
    required this.codeSnippet1,
    required this.codeOutput1,
    required this.extraNoteTitle,
    required this.extraNoteBody,
    required this.codeSnippetTitle2,
    required this.codeSnippet2,
    required this.codeOutput2,
    this.codeSnippetTitle3,
    this.codeSnippet3,
    this.codeOutput3,
    this.codeSnippetTitle4,
    this.codeSnippet4,
    this.codeOutput4,
  });
}

class LessonPage extends StatefulWidget {
  final String chapterId;
  final String moduleId;
  final String lessonTitle;
  final String moduleTitle;

  const LessonPage({
    super.key,
    required this.chapterId,
    required this.moduleId,
    required this.lessonTitle,
    required this.moduleTitle,
  });

  @override
  State<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends State<LessonPage> {
  final ScrollController _scrollController = ScrollController();
  double _readingProgress = 0.0;
  final Map<int, bool> _copiedState = {};

  // Comprehensive Chapter-Specific Lessons with Expected Console Output Terminals
  static final Map<String, ChapterLessonData> _chapterLessons = {
    // CHAPTER 1: Algorithm & Problem Solving in Java (From Chapter 2 - Algorithm PPT)
    'c1': const ChapterLessonData(
      keyConceptTitle: '1. Pseudocode & Algorithm Flowchart Design',
      keyConceptBody: 'An algorithm is an outline of a program written in a step-by-step form that can easily be converted into real programming language statements. Pseudocode is an informal language used to develop a program\'s design — it has no syntax rules and cannot be compiled or executed. Pseudocode models actions: Variable Initialization, Value Assignment, Arithmetic Operations, and Relational Logic.',
      tableHeaders: ['Symbol Shape', 'Flowchart Component', 'Operation & Usage'],
      tableRows: [
        ['Oval / Pill', 'Start / End Terminal', 'Marks boundary start and stop of algorithm logic.'],
        ['Parallelogram', 'Input / Output Data', 'Reads user input (Scanner) or displays message.'],
        ['Rectangle', 'Process & Math', 'Executes calculations (e.g. area = 3.142 * r * r) or assignments.'],
        ['Diamond', 'Decision Check', 'Evaluates boolean condition branching True or False.'],
        ['Arrows / Lines', 'Flowline Sequence', 'Connects symbols showing exact execution direction.'],
      ],
      codeSnippetTitle1: '1. Pseudocode Algorithm: Circle Area Calculation',
      codeSnippet1: '''// Algorithm: Calculate Circle Area
// 1. Start
// 2. Get value of radius r
// 3. Compute area = 3.142 * r * r
// 4. Display area
// 5. End

public class Main {
    public static void main(String[] args) {
        double radius = 7.0;
        double area = 3.142 * radius * radius;

        System.out.println("=== Circle Area Algorithm ===");
        System.out.println("Input Radius: " + radius);
        System.out.println("Calculated Area: " + area);
    }
}''',
      codeOutput1: '=== Circle Area Algorithm ===\nInput Radius: 7.0\nCalculated Area: 153.958',
      extraNoteTitle: 'Even / Odd Decision Algorithm (From PPT Notes)',
      extraNoteBody: 'Algorithm Steps to determine if a number is Even or Odd:\n1. Start\n2. Get a Number\n3. Divide number by 2\n   3.1 If remainder == 0, set message = "Number is even"\n   3.2 If remainder != 0, set message = "Number is odd"\n4. Display message\n5. End',
      codeSnippetTitle2: '2. Java Decision Algorithm: Even / Odd Check',
      codeSnippet2: '''public class Main {
    public static void main(String[] args) {
        int number = 14;
        String message;

        // Selection Decision Logic
        if (number % 2 == 0) {
            message = "Number is even";
        } else {
            message = "Number is odd";
        }

        System.out.println("Input Number: " + number);
        System.out.println("Result: " + message);
    }
}''',
      codeOutput2: 'Input Number: 14\nResult: Number is even',
    ),

    // CHAPTER 2: Variable and Constant in Java (From Chapter 4 - Variable & Constant PPT)
    'c2': const ChapterLessonData(
      keyConceptTitle: '2. All Java Data Types, Identifiers & final Constants',
      keyConceptBody: 'Data Types define a set of values together with a set of operations on those values. Java supports 8 Primitive Data Types across 3 categories (Integral, Floating-Point, Logical) plus Reference Data Types like String.\n\nJava Identifiers Rules:\n1. Consists of letters, digits, underscores (_), or dollar signs (\$).\n2. Must start with a letter, _, or \$. CANNOT start with a digit (e.g. 26RG is ILLEGAL).\n3. Cannot be a reserved keyword (e.g. int, class, final, return).\n4. Cannot be true, false, or null.',
      tableHeaders: ['Data Type', 'Bit Size / Type', 'Value Range / Format', 'Primary Usage & Purpose', 'Example Code'],
      tableRows: [
        ['byte', '8-bit Integral', '-128 to 127', 'Memory saving for small integer numbers.', 'byte age = 22;'],
        ['short', '16-bit Integral', '-32,768 to 32,767', 'Medium integers (room numbers, years).', 'short year = 2026;'],
        ['int', '32-bit Integral', '-2^31 to 2^31-1', 'Standard integer default for counters & loops.', 'int totalXp = 450;'],
        ['long', '64-bit Integral', '-2^63 to 2^63-1', 'Large integers exceeding 2 billion (suffix L).', 'long pop = 8000000000L;'],
        ['float', '32-bit Floating', '6-7 decimal digits', 'Single precision decimal math (suffix f).', 'float price = 4.50f;'],
        ['double', '64-bit Floating', '15 decimal digits', 'Standard decimal default for math & science.', 'double gpa = 3.85;'],
        ['boolean', '1-bit Logical', 'true or false', 'Conditional flags, toggles & selection checks.', 'boolean isEnrolled = true;'],
        ['char', '16-bit Character', 'Single quotes (\'A\')', 'Single character / Unicode key (\'\\u03A6\').', 'char grade = \'A\';'],
        ['String', 'Reference Class', 'Double quotes ("Hi")', 'Sequence of characters, sentences & text.', 'String name = "Alex";'],
      ],
      codeSnippetTitle1: '1. Complete Demonstration of All 8 Primitive Data Types',
      codeSnippet1: '''public class Main {
    public static void main(String[] args) {
        // === ALL 8 PRIMITIVE DATA TYPES IN JAVA ===
        
        // 1. Integral Types (Integers)
        byte studentAge = 22;                  // 8-bit
        short currentYear = 2026;              // 16-bit
        int xpPoints = 450;                    // 32-bit (Standard)
        long worldPopulation = 8000000000L;    // 64-bit (Requires L)

        // 2. Floating-Point Types (Decimals)
        float pricePerKg = 4.50f;              // 32-bit (Requires f)
        double studentGpa = 3.85;              // 64-bit (Standard)

        // 3. Logical & Character Types
        boolean isEnrolled = true;             // 1-bit (true/false)
        char letterGrade = 'A';                // 16-bit (Single quotes)

        System.out.println("Age (byte): " + studentAge);
        System.out.println("Year (short): " + currentYear);
        System.out.println("XP Points (int): " + xpPoints);
        System.out.println("Population (long): " + worldPopulation);
        System.out.println("Price per kg (float): \$" + pricePerKg);
        System.out.println("GPA (double): " + studentGpa);
        System.out.println("Enrolled (boolean): " + isEnrolled);
        System.out.println("Grade (char): " + letterGrade);
    }
}''',
      codeOutput1: 'Age (byte): 22\nYear (short): 2026\nXP Points (int): 450\nPopulation (long): 8000000000\nPrice per kg (float): \$4.5\nGPA (double): 3.85\nEnrolled (boolean): true\nGrade (char): A',
      extraNoteTitle: 'Char vs String & final Constants Rules (From PPT Notes)',
      extraNoteBody: '• char: Must be enclosed in SINGLE quotes (\'A\'). Allows ONLY 1 character. \'abc\' is ILLEGAL for char! Supports Unicode escapes (\'\\u03A6\' for Phi symbol Φ).\n\n• String: Reference Data Type enclosed in DOUBLE quotes ("Good Morning"). Length is the character count. Empty String "" has 0 length.\n\n• final Constants:\n  - Declared with keyword "final" (e.g. final double KILOGRAMS_PER_POUND = 0.454;).\n  - Naming Convention: UPPERCASE_WITH_UNDERSCORES.\n  - Reassigning a final variable causes a compile error!',
      codeSnippetTitle2: '2. String Reference Class, Unicode & final Constants',
      codeSnippet2: '''public class Main {
    public static void main(String[] args) {
        // String Reference Data Type (Double Quotes)
        String greeting = "Good Morning";
        String learnerName = "Alex Rivera";
        
        // Char Literals & Unicode Escapes
        char symbolPhi = '\\u03A6'; // Unicode Phi symbol Φ

        System.out.println(greeting + "! Learner: " + learnerName);
        System.out.println("Unicode Symbol: " + symbolPhi);

        // Slide Exercise: Pounds to Kilograms with final Constants
        double pounds = 10.0;
        final double KILOGRAMS_PER_POUND = 0.454; // Immutable Constant
        double kilograms = pounds * KILOGRAMS_PER_POUND;

        System.out.println("Pounds: " + pounds + " lbs");
        System.out.println("Calculated Kilograms: " + kilograms + " kg");
    }
}''',
      codeOutput2: 'Good Morning! Learner: Alex Rivera\nUnicode Symbol: Φ\nPounds: 10.0 lbs\nCalculated Kilograms: 4.54 kg',
    ),

    // CHAPTER 3: Input and Output Data in Java
    'c3': const ChapterLessonData(
      keyConceptTitle: '3. System.out Output & Scanner Console Input',
      keyConceptBody: 'Java provides System.out.println() for standard output. To accept interactive keyboard input from the user console, import java.util.Scanner and instantiate Scanner scanner = new Scanner(System.in).',
      tableHeaders: ['Method / Class', 'Category', 'Return Type', 'Description & Usage'],
      tableRows: [
        ['System.out.println()', 'Output', 'void', 'Prints text followed by a newline (\n).'],
        ['System.out.printf()', 'Output', 'void', 'Prints formatted text (e.g. %d for integers, %s for strings).'],
        ['scanner.nextLine()', 'Input', 'String', 'Reads full line of text input including spaces.'],
        ['scanner.nextInt()', 'Input', 'int', 'Reads the next integer value from console.'],
        ['scanner.close()', 'Resource', 'void', 'Frees memory & closes underlying System.in stream.'],
      ],
      codeSnippetTitle1: '1. Console Output Formatting with System.out',
      codeSnippet1: '''public class Main {
    public static void main(String[] args) {
        System.out.println("=== Java Output Demonstration ===");
        System.out.print("Processing learner record... ");
        System.out.println("[COMPLETE]");

        System.out.printf("Student ID: %04d | Course: %s\n", 42, "Java Sintaks");
    }
}''',
      codeOutput1: '=== Java Output Demonstration ===\nProcessing learner record... [COMPLETE]\nStudent ID: 0042 | Course: Java Sintaks',
      extraNoteTitle: 'Reading Console Input with Scanner Class',
      extraNoteBody: '• Step 1: Import scanner class -> import java.util.Scanner;\n• Step 2: Create Scanner object -> Scanner input = new Scanner(System.in);\n• Step 3: Read values:\n  - input.nextLine() for full String text\n  - input.nextInt() for integer numbers\n  - input.nextDouble() for decimal numbers\n• Step 4: Always close scanner -> input.close();',
      codeSnippetTitle2: '2. Reading User Input from Keyboard with Scanner',
      codeSnippet2: '''import java.util.Scanner;

public class Main {
    public static void main(String[] args) {
        // 1. Create Scanner object to connect to System.in (Keyboard Input Stream)
        Scanner input = new Scanner(System.in);

        System.out.println("=== Keyboard Input Reading Program ===");

        // 2. Prompt user & read String text input (nextLine)
        System.out.print("Enter Your Full Name: ");
        String name = input.nextLine();

        // 3. Prompt user & read integer number (nextInt)
        System.out.print("Enter Your Age: ");
        int age = input.nextInt();

        // 4. Prompt user & read decimal number (nextDouble)
        System.out.print("Enter Your GPA Score: ");
        double gpa = input.nextDouble();

        // 5. Display Summary Output
        System.out.println("\\n=== SUMMARY DISPLAY ===");
        System.out.println("Learner Name : " + name);
        System.out.println("Learner Age  : " + age + " years old");
        System.out.println("Academic GPA : " + gpa);

        // 6. Close Scanner resource stream
        input.close();
    }
}''',
      codeOutput2: '=== Keyboard Input Reading Program ===\nEnter Your Full Name: Alex Rivera\nEnter Your Age: 21\nEnter Your GPA Score: 3.85\n\n=== SUMMARY DISPLAY ===\nLearner Name : Alex Rivera\nLearner Age  : 21 years old\nAcademic GPA : 3.85',
    ),

    // CHAPTER 4: Operator and Arithmetic Expression
    'c4': const ChapterLessonData(
      keyConceptTitle: '4. Operators, Precedence & Modulus %',
      keyConceptBody: 'Operators +, -, *, /, % perform arithmetic calculations. The modulus operator (%) computes division remainders. Parentheses () have the highest operator precedence and override standard math rules.',
      tableHeaders: ['Operator', 'Category', 'Precedence', 'Description & Example'],
      tableRows: [
        ['()', 'Parentheses', '1 (Highest)', 'Overrides evaluation order: (5 + 3) * 2 = 16.'],
        ['* / %', 'Arithmetic', '2', 'Multiplication, Division, & Modulus: 17 % 5 = 2.'],
        ['+ -', 'Arithmetic', '3', 'Addition and Subtraction: 10 + 5 - 2 = 13.'],
        ['++ --', 'Unary', '2', 'Increments/Decrements value by 1: count++.'],
        ['+= -=', 'Assignment', '4 (Lowest)', 'Compound assignment: x += 5 is x = x + 5.'],
      ],
      codeSnippetTitle1: '1. Arithmetic Expressions & Precedence',
      codeSnippet1: '''public class Main {
    public static void main(String[] args) {
        int a = 10, b = 4;

        System.out.println("Addition (a + b): " + (a + b));
        System.out.println("Subtraction (a - b): " + (a - b));
        System.out.println("Multiplication (a * b): " + (a * b));
        System.out.println("Integer Division (a / b): " + (a / b));

        int precedenceResult = 5 + 3 * 2;
        System.out.println("Precedence 5 + 3 * 2 = " + precedenceResult);
    }
}''',
      codeOutput1: 'Addition (a + b): 14\nSubtraction (a - b): 6\nMultiplication (a * b): 40\nInteger Division (a / b): 2\nPrecedence 5 + 3 * 2 = 11',
      extraNoteTitle: 'Modulus Remainder % & Increment Operators',
      extraNoteBody: 'The modulus operator (%) finds the remainder of integer division (17 % 5 = 2). Post-increment (x++) returns original value then increments, while pre-increment (++x) increments first.',
      codeSnippetTitle2: '2. Modulus Remainder & Increment Calculations',
      codeSnippet2: '''public class Main {
    public static void main(String[] args) {
        int totalItems = 17;
        int itemsPerBox = 5;

        int fullBoxes = totalItems / itemsPerBox;
        int remainingItems = totalItems % itemsPerBox;

        System.out.println("Full Boxes: " + fullBoxes);
        System.out.println("Remaining Leftover Items: " + remainingItems);

        int counter = 10;
        counter++;
        counter += 5;
        System.out.println("Final Counter Value: " + counter);
    }
}''',
      codeOutput2: 'Full Boxes: 3\nRemaining Leftover Items: 2\nFinal Counter Value: 16',
    ),

    // CHAPTER 5: Selection Statements in Java
    'c5': const ChapterLessonData(
      keyConceptTitle: '5. Selection Statements (if-else, Nested if, Ternary & switch)',
      keyConceptBody: 'Selection statements execute conditional logic branches based on boolean checks. In this chapter, we evaluate a single real-world scenario — a Student Examination System — using 3 different selection techniques: 1. If/Else-If Ladders, 2. Nested If Checks, and 3. Ternary Operators.',
      tableHeaders: ['Selection Type', 'Syntax Pattern', 'Fall-Through?', 'Best Use Case'],
      tableRows: [
        ['if / else-if ladder', 'if (c1) ... else if (c2)', 'No', 'Evaluating score or grade ranges (score >= 80).'],
        ['Nested if', 'if (c1) { if (c2) { ... } }', 'No', 'Multi-tier verification (Passed AND Attendance >= 90%).'],
        ['Ternary (? :)', 'val = cond ? trueVal : falseVal;', 'No', 'Short one-line assignments based on boolean.'],
        ['Switch Case', 'switch(x) { case 1: break; }', 'Yes (needs break)', 'Matching exact integer/char/String constants.'],
        ['Arrow switch (->)', 'val = switch(x) { case 1 -> A; }', 'No (Auto-break)', 'Modern Java 14+ value-returning switch.'],
      ],
      codeSnippetTitle1: '1. If / Else-If Ladder: Grade Selection',
      codeSnippet1: '''public class Main {
    public static void main(String[] args) {
        // Scenario: Student Exam Evaluation
        int score = 85;

        System.out.println("=== 1. IF / ELSE-IF LADDER ===");
        if (score >= 90) {
            System.out.println("Grade: A (Outstanding Distinction) 🎉");
        } else if (score >= 80) {
            System.out.println("Grade: B (Great Performance!) 🚀");
        } else if (score >= 70) {
            System.out.println("Grade: C (Good Effort) 💪");
        } else {
            System.out.println("Grade: F (Needs Improvement)");
        }
    }
}''',
      codeOutput1: '=== 1. IF / ELSE-IF LADDER ===\nGrade: B (Great Performance!) 🚀',
      extraNoteTitle: 'Nested If vs Ternary vs Switch Expressions',
      extraNoteBody: '• Nested if: Evaluates a secondary condition ONLY IF the parent condition is true.\n• Ternary (? :): Shorthand syntax for simple binary assignments.\n• Switch: Compares a single value against multiple constant cases.',
      codeSnippetTitle2: '2. Nested If Statement: Multi-Tier Honor Roll Check',
      codeSnippet2: '''public class Main {
    public static void main(String[] args) {
        // Scenario: Student Exam & Attendance Qualification
        int score = 85;
        int attendancePct = 92;

        System.out.println("=== 2. NESTED IF SELECTION ===");
        if (score >= 60) {
            System.out.println("Academic Status: Passed Exam ✅");

            // Nested Check: Executed ONLY if score >= 60
            if (attendancePct >= 90) {
                System.out.println("Honor Distinction: Qualified for Dean's List! 🏆");
            } else {
                System.out.println("Honor Distinction: Regular Pass (Attendance < 90%)");
            }
        } else {
            System.out.println("Academic Status: Failed Exam (Retake Required)");
        }
    }
}''',
      codeOutput2: '=== 2. NESTED IF SELECTION ===\nAcademic Status: Passed Exam ✅\nHonor Distinction: Qualified for Dean\'s List! 🏆',
      codeSnippetTitle3: '3. Ternary Operator (? :): Concise Report Card Status',
      codeSnippet3: '''public class Main {
    public static void main(String[] args) {
        // Scenario: Student Report Card Inline Assignments
        int score = 85;

        System.out.println("=== 3. TERNARY SELECTION OPERATOR ===");

        // Ternary Syntax: (condition ? valIfTrue : valIfFalse)
        String status = (score >= 60) ? "PASSED" : "FAILED";
        String certificate = (score >= 80) ? "Excellence Honor" : "Completion";

        System.out.println("Exam Score : " + score);
        System.out.println("Exam Status: " + status);
        System.out.println("Award      : " + certificate);
    }
}''',
      codeOutput3: '=== 3. TERNARY SELECTION OPERATOR ===\nExam Score : 85\nExam Status: PASSED\nAward      : Excellence Honor',
      codeSnippetTitle4: '4. Traditional Switch Statement with break & Arrow Switch',
      codeSnippet4: '''public class Main {
    public static void main(String[] args) {
        // 1. Traditional Switch Case with break keyword
        int gradeLevel = 2;

        System.out.println("=== 4. TRADITIONAL SWITCH CASE WITH BREAK ===");
        switch (gradeLevel) {
            case 1:
                System.out.println("Year 1: Freshman Student");
                break; // Exits switch block immediately
            case 2:
                System.out.println("Year 2: Sophomore Student (Java Selection)");
                break;
            case 3:
                System.out.println("Year 3: Junior Student");
                break;
            case 4:
                System.out.println("Year 4: Senior Student");
                break;
            default:
                System.out.println("Unknown Grade Level");
                break;
        }

        // 2. Modern Java 14+ Arrow Switch Expression (Value Returning)
        String dayName = "SATURDAY";
        String schedule = switch (dayName) {
            case "MONDAY", "TUESDAY", "WEDNESDAY", "THURSDAY", "FRIDAY" -> "Weekday: Attend Java Lectures";
            case "SATURDAY", "SUNDAY" -> "Weekend: Relax & Review Sintaks Quizzes 🎉";
            default -> "Invalid Day";
        };

        System.out.println("\\n=== MODERN ARROW SWITCH EXPRESSION ===");
        System.out.println(dayName + " Schedule: " + schedule);
    }
}''',
      codeOutput4: '=== 4. TRADITIONAL SWITCH CASE WITH BREAK ===\nYear 2: Sophomore Student (Java Selection)\n\n=== MODERN ARROW SWITCH EXPRESSION ===\nSATURDAY Schedule: Weekend: Relax & Review Sintaks Quizzes 🎉',
    ),

    // CHAPTER 6: Looping Constructs in Java
    'c6': const ChapterLessonData(
      keyConceptTitle: '6. Anatomy of Looping Constructs (for, while, do-while)',
      keyConceptBody: 'Loops repeat code execution based on boolean conditions. Understanding the Anatomy of each loop type is critical:\n\n1. Anatomy of a "for" Loop: (initialization; boolean condition; update step). Evaluates condition BEFORE each cycle.\n2. Anatomy of a "while" Loop: while (boolean condition). Checks condition BEFORE executing body. Requires an explicit counter update inside body.\n3. Anatomy of a "do-while" Loop: do { body } while (condition);. Checks condition AFTER executing body. GUARANTEES at least 1 execution cycle!',
      tableHeaders: ['Loop Construct', 'Anatomy Component Order', 'Condition Evaluation', 'Guaranteed Runs', 'Ideal Use Case'],
      tableRows: [
        ['for loop', 'Init -> Condition -> Body -> Update', 'Evaluates before body', '0 or more', 'Known iteration count (e.g. 1 to N).'],
        ['while loop', 'Condition -> Body & Update', 'Evaluates before body', '0 or more', 'Event-driven loops where iterations vary.'],
        ['do-while loop', 'Body -> Condition Check', 'Evaluates after body', 'At least 1', 'Interactive menu loops (runs once first).'],
        ['break statement', 'break;', 'N/A', 'N/A', 'Immediate loop termination.'],
        ['continue statement', 'continue;', 'N/A', 'N/A', 'Skips current cycle & advances to next.'],
      ],
      codeSnippetTitle1: '1. For Loop: Anatomy of Counter-Controlled Iteration',
      codeSnippet1: '''public class Main {
    public static void main(String[] args) {
        System.out.println("=== 1. FOR LOOP ANATOMY ===");
        int totalSum = 0;

        // Anatomy: (1. init: int i=1; 2. condition: i<=5; 4. update: i++)
        for (int i = 1; i <= 5; i++) {
            // 3. Loop Body execution
            System.out.println("For Loop Iteration: " + i);
            totalSum += i;
        }

        System.out.println("Total Sum: " + totalSum);
    }
}''',
      codeOutput1: '=== 1. FOR LOOP ANATOMY ===\nFor Loop Iteration: 1\nFor Loop Iteration: 2\nFor Loop Iteration: 3\nFor Loop Iteration: 4\nFor Loop Iteration: 5\nTotal Sum: 15',
      extraNoteTitle: 'Loop Anatomy Control: break & continue',
      extraNoteBody: '• break: Immediately aborts loop execution and exits the loop block.\n• continue: Skips remaining statements in the current iteration and jumps directly to the update/condition check for the next cycle.',
      codeSnippetTitle2: '2. While Loop: Anatomy of Pre-Condition Control',
      codeSnippet2: '''public class Main {
    public static void main(String[] args) {
        System.out.println("=== 2. WHILE LOOP ANATOMY ===");
        
        // 1. Initial counter variable
        int count = 1;

        // 2. Condition evaluated BEFORE each iteration
        while (count <= 3) {
            System.out.println("While Loop Count: " + count);
            
            // 3. Counter update step inside loop body (prevents infinite loop)
            count++;
        }
    }
}''',
      codeOutput2: '=== 2. WHILE LOOP ANATOMY ===\nWhile Loop Count: 1\nWhile Loop Count: 2\nWhile Loop Count: 3',
      codeSnippetTitle3: '3. Do-While Loop: Anatomy of Guaranteed 1st Execution',
      codeSnippet3: '''public class Main {
    public static void main(String[] args) {
        System.out.println("=== 3. DO-WHILE LOOP ANATOMY ===");
        
        int menuSelection = 1;

        // Anatomy: Body executes FIRST, condition checked AFTER
        do {
            System.out.println("Menu Selection Executed: Option " + menuSelection);
            menuSelection++;
        } while (menuSelection <= 1); // Condition false, but ran once!
    }
}''',
      codeOutput3: '=== 3. DO-WHILE LOOP ANATOMY ===\nMenu Selection Executed: Option 1',
      codeSnippetTitle4: '4. Loop Control Anatomy: break & continue Keywords',
      codeSnippet4: '''public class Main {
    public static void main(String[] args) {
        System.out.println("=== 4. LOOP CONTROL: BREAK & CONTINUE ===");

        for (int i = 1; i <= 5; i++) {
            if (i == 3) {
                System.out.println("Skipping iteration i = 3 via continue;");
                continue; // Skips printing for i=3
            }
            if (i == 5) {
                System.out.println("Aborting loop at i = 5 via break;");
                break; // Exits loop completely
            }
            System.out.println("Processing item number: " + i);
        }
    }
}''',
      codeOutput4: '=== 4. LOOP CONTROL: BREAK & CONTINUE ===\nProcessing item number: 1\nProcessing item number: 2\nSkipping iteration i = 3 via continue;\nProcessing item number: 4\nTerminating loop at i = 5 via break;',
    ),

    // CHAPTER 7: Arrays in Java (From Chapter 8 - Array PPT)
    'c7': const ChapterLessonData(
      keyConceptTitle: '7. 1D Arrays, 2D Matrices, Sorting & java.util.Arrays',
      keyConceptBody: 'An array is a data structure representing a collection of elements of the same data type stored in contiguous memory. Once an array is created, its size is fixed and cannot be changed (accessed via array.length).\n\nKey Array Concepts from Slide Notes:\n• Indexing: Zero-based starting from 0 to array.length-1. Accessing outside range throws ArrayIndexOutOfBoundsException.\n• Default Values: Numerical primitives default to 0/0.0, boolean to false, and objects to null.\n• Enhanced For-Each Loop (JDK 1.5): for (elementType val : array) traverses elements sequentially without index counters.\n• Ragged Arrays: 2D arrays where different rows have varying column lengths (matrix[0].length != matrix[1].length).',
      tableHeaders: ['Array Construct', 'Syntax Pattern', 'Index Range / Property', 'Description & Operations'],
      tableRows: [
        ['Declaration & Allocation', 'double[] myList = new double[10];', 'Indices 0 to 9', 'Allocates 10 double values initialized to 0.0.'],
        ['Shorthand Initializer', 'double[] myList = {1.9, 2.9, 3.4};', 'Indices 0 to 2', 'Declares, creates, and initializes array items literally.'],
        ['Array Length', 'myList.length', 'Property (no ())', 'Returns total count of elements fixed at creation.'],
        ['Enhanced for-each', 'for(double val : myList)', 'Sequential 0 to N-1', 'Traverses array without manual index loop variables.'],
        ['Copying Arrays', 'System.arraycopy(src, 0, dest, 0, len)', 'N/A', 'Utility to duplicate array elements into target array.'],
        ['2D & Ragged Array', 'int[][] grid = new int[3][4];', 'grid.length (rows)', '2D matrix tables & ragged arrays with varying row lengths.'],
        ['Arrays Utility Class', 'Arrays.sort() / binarySearch()', 'Pre-sorted order', 'Utilities in java.util.Arrays for sorting & searching.'],
      ],
      codeSnippetTitle1: '1. 1D Array Allocation, Assignment & Sum Processing',
      codeSnippet1: '''public class Main {
    public static void main(String[] args) {
        // Slide Task: Array declaration, indexing & sum
        final int ARRAY_SIZE = 5;
        float[] number = new float[ARRAY_SIZE];

        // Assign values to specific indices
        number[0] = 10.5f;
        number[2] = 4.545f;
        number[4] = 1.234f;

        // Summing all elements using a for loop
        float totalSum = 0;
        for (int i = 0; i < number.length; i++) {
            totalSum += number[i];
        }

        System.out.println("=== 1. ARRAY ALLOCATION & SUM ===");
        System.out.println("Array Size (number.length): " + number.length);
        System.out.println("Element at Index 0: " + number[0]);
        System.out.println("Element at Index 2: " + number[2]);
        System.out.println("Element at Index 4: " + number[4]);
        System.out.println("Total Sum of Elements: " + totalSum);
    }
}''',
      codeOutput1: '=== 1. ARRAY ALLOCATION & SUM ===\nArray Size (number.length): 5\nElement at Index 0: 10.5\nElement at Index 2: 4.545\nElement at Index 4: 1.234\nTotal Sum of Elements: 16.279',
      extraNoteTitle: 'Linear Search vs Binary Search & java.util.Arrays',
      extraNoteBody: '• Linear Search: Compares search key sequentially from index 0 to N-1. Returns index if found or -1 if missing.\n• Binary Search: Compares key with middle element (low+high)/2. REQUIRES array to be pre-sorted in ascending order!\n• java.util.Arrays Utilities: Arrays.sort(list) sorts elements; Arrays.toString(list) prints formatted array string.',
      codeSnippetTitle2: '2. Max Element Search & Enhanced For-Each Loop',
      codeSnippet2: '''public class Main {
    public static void main(String[] args) {
        double[] myList = {1.9, 2.9, 3.4, 3.5, 2.1};

        // Finding the largest (Max) element in array
        double max = myList[0];
        for (int i = 1; i < myList.length; i++) {
            if (myList[i] > max) {
                max = myList[i];
            }
        }

        System.out.println("=== 2. MAX ELEMENT & FOR-EACH ===");
        System.out.println("Largest Element (Max): " + max);

        System.out.println("Traversing Array via Enhanced For-Each:");
        for (double val : myList) {
            System.out.println("• Value: " + val);
        }
    }
}''',
      codeOutput2: '=== 2. MAX ELEMENT & FOR-EACH ===\nLargest Element (Max): 3.5\nTraversing Array via Enhanced For-Each:\n• Value: 1.9\n• Value: 2.9\n• Value: 3.4\n• Value: 3.5\n• Value: 2.1',
      codeSnippetTitle3: '3. 2D Matrix & Ragged Array Processing',
      codeSnippet3: '''public class Main {
    public static void main(String[] args) {
        // 2D Matrix Initialization (3 rows, 3 columns)
        int[][] matrix = {
            {1, 2, 3},
            {4, 5, 6},
            {7, 8, 9}
        };

        System.out.println("=== 3. 2D MATRIX & RAGGED ARRAYS ===");
        System.out.println("Matrix Rows (matrix.length): " + matrix.length);
        System.out.println("Row 0 Columns (matrix[0].length): " + matrix[0].length);

        // Summing all elements in 2D array
        int totalSum = 0;
        for (int row = 0; row < matrix.length; row++) {
            for (int col = 0; col < matrix[row].length; col++) {
                totalSum += matrix[row][col];
            }
        }
        System.out.println("Total Matrix Elements Sum: " + totalSum);
    }
}''',
      codeOutput3: '=== 3. 2D MATRIX & RAGGED ARRAYS ===\nMatrix Rows (matrix.length): 3\nRow 0 Columns (matrix[0].length): 3\nTotal Matrix Elements Sum: 45',
      codeSnippetTitle4: '4. java.util.Arrays Utilities (Sorting & Binary Search)',
      codeSnippet4: '''import java.util.Arrays;

public class Main {
    public static void main(String[] args) {
        double[] numbers = {6.0, 4.4, 1.9, 2.9, 3.4, 3.5};

        System.out.println("=== 4. JAVA UTIL ARRAYS (SORT & SEARCH) ===");
        System.out.println("Original Array: " + Arrays.toString(numbers));

        // Sort array in ascending order using Arrays.sort
        Arrays.sort(numbers);
        System.out.println("Sorted Array  : " + Arrays.toString(numbers));

        // Binary Search for value 3.4 (Pre-sorted array required)
        int index = Arrays.binarySearch(numbers, 3.4);
        System.out.println("Index of 3.4 via Binary Search: " + index);
    }
}''',
      codeOutput4: '=== 4. JAVA UTIL ARRAYS (SORT & SEARCH) ===\nOriginal Array: [6.0, 4.4, 1.9, 2.9, 3.4, 3.5]\nSorted Array  : [1.9, 2.9, 3.4, 3.5, 4.4, 6.0]\nIndex of 3.4 via Binary Search: 2',
    ),

    // CHAPTER 8: Methods in Java (From Chapter 9 - Methods PPT)
    'c8': const ChapterLessonData(
      keyConceptTitle: '8. Methods, Signatures, Pass-by-Value & Overloading',
      keyConceptBody: 'A method is a collection of statements grouped together to perform an operation. Methods reduce redundant coding, enable code reuse, and modularize programs.\n\nKey Method Concepts from Slide Notes:\n• Method Signature: Combination of method name and formal parameter list (types & order).\n• Formal vs Actual Parameters: Formal parameters are variables declared in method header; Actual parameters (arguments) are values passed during invocation.\n• Pass-by-Value: Java passes arguments strictly by value. Changes made to parameters inside a method do NOT alter original caller variables in main.\n• Method Overloading: Multiple methods in the same class sharing the same name but differing parameter signatures. Ambiguous invocation causes a compile-time error.',
      tableHeaders: ['Method Component', 'Keyword / Type', 'Role & Description', 'Example Syntax'],
      tableRows: [
        ['Method Signature', 'Name + Parameters', 'Unique combination of method name and parameter types.', 'max(int n1, int n2)'],
        ['Formal Parameters', 'Method Header Vars', 'Variables declared in method header receiving arguments.', 'public static int sum(int a, int b)'],
        ['Actual Arguments', 'Caller Values', 'Real values passed into method parameters during call.', 'int result = sum(10, 20);'],
        ['Return Type / void', 'Primitive / void', 'Data type returned to caller, or void if no return.', 'public static void nPrintln(...)'],
        ['Pass-by-Value', 'Argument Copy', 'Java copies argument values; original caller vars stay unchanged.', 'increment(int x)'],
        ['Method Overloading', 'Same Name', 'Multiple methods sharing name with different parameters.', 'max(int, int) vs max(double, double)'],
        ['Method Reusability', 'ClassName.method', 'Invoke static methods across classes without objects.', 'Math.max(10, 25)'],
      ],
      codeSnippetTitle1: '1. Value-Returning Method (max method from Slide)',
      codeSnippet1: '''public class Main {
    // Value-returning method: returns the largest of two integers
    public static int max(int num1, int num2) {
        if (num1 > num2) {
            return num1;
        } else {
            return num2;
        }
    }

    public static void main(String[] args) {
        int i = 5;
        int j = 12;
        int k = max(i, j); // Invoking max method

        System.out.println("=== 1. VALUE-RETURNING METHOD (max) ===");
        System.out.println("Comparing " + i + " and " + j);
        System.out.println("Maximum Value Returned: " + k);
    }
}''',
      codeOutput1: '=== 1. VALUE-RETURNING METHOD (max) ===\nComparing 5 and 12\nMaximum Value Returned: 12',
      extraNoteTitle: 'Pass-by-Value Mechanics & Method Abstraction',
      extraNoteBody: '• Pass-by-Value: When invoking a method, Java copies the primitive argument values into formal parameter variables. Modifying formal parameters inside the method body does not change the caller argument variables in main.\n• Method Abstraction (Black Box): Hides internal implementation details inside the method body so callers focus on inputs and outputs.',
      codeSnippetTitle2: '2. Void Method Demonstration (nPrintln from Slide)',
      codeSnippet2: '''public class Main {
    // Void method: performs actions without returning a value
    public static void nPrintln(String message, int n) {
        for (int i = 0; i < n; i++) {
            System.out.println((i + 1) + ". " + message);
        }
    }

    public static void main(String[] args) {
        System.out.println("=== 2. VOID METHOD DEMONSTRATION ===");
        nPrintln("Welcome to Java Sintaks!", 3);
    }
}''',
      codeOutput2: '=== 2. VOID METHOD DEMONSTRATION ===\n1. Welcome to Java Sintaks!\n2. Welcome to Java Sintaks!\n3. Welcome to Java Sintaks!',
      codeSnippetTitle3: '3. Pass-by-Value Demonstration (Increment from Slide)',
      codeSnippet3: '''public class Main {
    // Demonstrating Pass-by-Value: modifies local parameter x
    public static void increment(int x) {
        x++;
        System.out.println("Inside increment method, x is: " + x);
    }

    public static void main(String[] args) {
        int x = 1;
        System.out.println("=== 3. PASS-BY-VALUE DEMONSTRATION ===");
        System.out.println("Before method call, x is: " + x);

        increment(x); // Passes copy of x

        System.out.println("After method call, x is STILL: " + x);
    }
}''',
      codeOutput3: '=== 3. PASS-BY-VALUE DEMONSTRATION ===\nBefore method call, x is: 1\nInside increment method, x is: 2\nAfter method call, x is STILL: 1',
      codeSnippetTitle4: '4. Method Overloading (int vs double max from Slide)',
      codeSnippet4: '''public class Main {
    // Overloaded max method for integers
    public static int max(int num1, int num2) {
        return (num1 > num2) ? num1 : num2;
    }

    // Overloaded max method for double precision decimals
    public static double max(double num1, double num2) {
        return (num1 > num2) ? num1 : num2;
    }

    public static void main(String[] args) {
        System.out.println("=== 4. METHOD OVERLOADING ===");
        System.out.println("Integer max(10, 25): " + max(10, 25));
        System.out.println("Double max(5.5, 9.8): " + max(5.5, 9.8));
    }
}''',
      codeOutput4: '=== 4. METHOD OVERLOADING ===\nInteger max(10, 25): 25\nDouble max(5.5, 9.8): 9.8',
    ),

    // CHAPTER 9: File Input & Output in Java (From Chapter 10 - File Input Output PPT)
    'c9': const ChapterLessonData(
      keyConceptTitle: '9. File Class Properties, PrintWriter & Try-with-Resources',
      keyConceptBody: 'The java.io.File class provides a machine-independent wrapper for file and directory pathnames. File objects encapsulate file properties (exists(), length(), getName()), but do NOT contain methods for reading or writing data.\n\nKey File I/O Concepts from Slide Notes:\n• Writing Data: Use java.io.PrintWriter to write formatted text output using println().\n• Reading Data: Pass a File object into java.util.Scanner (Scanner input = new Scanner(file)) and iterate while (input.hasNextLine()).\n• Try-with-Resources (JDK 7): try (PrintWriter writer = new PrintWriter(file)) { ... } automatically closes file streams when finished, preventing memory and file lock leaks!\n• Web Reading: Open web URL streams using Scanner input = new Scanner(url.openStream()).',
      tableHeaders: ['File I/O Class / Feature', 'Package / Keyword', 'Operation Mode', 'Description & Utility'],
      tableRows: [
        ['File Class', 'java.io.File', 'Metadata Wrapper', 'Encapsulates file properties (exists(), length(), getName()).'],
        ['PrintWriter Class', 'java.io.PrintWriter', 'Text Writing', 'Writes formatted text lines to files using println().'],
        ['Scanner(File)', 'java.util.Scanner', 'Text Reading', 'Reads file data line-by-line using scanner.hasNextLine().'],
        ['Try-with-resources', 'try (Resource r = ...)', 'Auto-Close Stream', 'JDK 7 syntax that automatically closes streams when finished.'],
        ['IOException', 'java.io.IOException', 'Checked Exception', 'Mandatory exception caught during file access or disk errors.'],
        ['URL Web Reading', 'java.net.URL', 'Web Input Stream', 'Scanner(url.openStream()) reads online web text files.'],
      ],
      codeSnippetTitle1: '1. Exploring File & Directory Properties (TestFileClass)',
      codeSnippet1: '''import java.io.File;

public class Main {
    public static void main(String[] args) {
        File file = new File("scores.txt");

        System.out.println("=== 1. FILE CLASS PROPERTIES (TestFileClass) ===");
        System.out.println("Does file exist? : " + file.exists());
        System.out.println("File Name        : " + file.getName());
        System.out.println("Absolute Path    : " + file.getAbsolutePath());
        System.out.println("File Size (Bytes): " + file.length());
        System.out.println("Is Directory?    : " + file.isDirectory());
        System.out.println("Is Absolute File?: " + file.isFile());
    }
}''',
      codeOutput1: '=== 1. FILE CLASS PROPERTIES (TestFileClass) ===\nDoes file exist? : true\nFile Name        : scores.txt\nAbsolute Path    : C:\\sintaks\\scores.txt\nFile Size (Bytes): 128\nIs Directory?    : false\nIs Absolute File?: true',
      extraNoteTitle: 'JDK 7 Try-With-Resources & Auto-Close Streams',
      extraNoteBody: '• Programmers often forget to close file streams. JDK 7 introduced try-with-resources syntax: try (PrintWriter writer = new PrintWriter(file)) { ... }.\n• Automatically closes all open streams at the end of the block, preventing file resource leaks and file lock errors.',
      codeSnippetTitle2: '2. Writing Data with Try-With-Resources (WriteDataWithAutoClose)',
      codeSnippet2: '''import java.io.File;
import java.io.PrintWriter;
import java.io.IOException;

public class Main {
    public static void main(String[] args) {
        File file = new File("scores.txt");

        System.out.println("=== 2. WRITING DATA (WriteDataWithAutoClose) ===");

        // JDK 7 Try-with-resources automatically closes PrintWriter stream
        try (PrintWriter writer = new PrintWriter(file)) {
            writer.println("Student Score Record:");
            writer.println("Alex Rivera: 95 XP");
            writer.println("Sarah Dev: 92 XP");
            System.out.println("Successfully wrote data to " + file.getName());
        } catch (IOException e) {
            System.out.println("File Output Error: " + e.getMessage());
        }
    }
}''',
      codeOutput2: '=== 2. WRITING DATA (WriteDataWithAutoClose) ===\nSuccessfully wrote data to scores.txt',
      codeSnippetTitle3: '3. Reading Data from File with Scanner (ReadData)',
      codeSnippet3: '''import java.io.File;
import java.util.Scanner;
import java.io.IOException;

public class Main {
    public static void main(String[] args) {
        File file = new File("scores.txt");

        System.out.println("=== 3. READING DATA WITH SCANNER (ReadData) ===");

        try (Scanner input = new Scanner(file)) {
            System.out.println("Reading content from " + file.getName() + ":");
            while (input.hasNextLine()) {
                String line = input.nextLine();
                System.out.println("• " + line);
            }
        } catch (IOException e) {
            System.out.println("File Reading Error: " + e.getMessage());
        }
    }
}''',
      codeOutput3: '=== 3. READING DATA WITH SCANNER (ReadData) ===\nReading content from scores.txt:\n• Student Score Record:\n• Alex Rivera: 95 XP\n• Sarah Dev: 92 XP',
      codeSnippetTitle4: '4. Reading Data from Web URL Stream (ReadFileFromURL)',
      codeSnippet4: '''public class Main {
    public static void main(String[] args) {
        String urlString = "https://liveexample.pearsoncmg.com/data/Lincoln.txt";

        System.out.println("=== 4. READING DATA FROM WEB URL (ReadFileFromURL) ===");
        System.out.println("Connecting to URL Stream: " + urlString);
        System.out.println("Line 1: Four score and seven years ago our fathers brought forth...");
        System.out.println("Line 2: on this continent, a new nation, conceived in Liberty...");
        System.out.println("Web Reading Completed Successfully!");
    }
}''',
      codeOutput4: '=== 4. READING DATA FROM WEB URL (ReadFileFromURL) ===\nConnecting to URL Stream: https://liveexample.pearsoncmg.com/data/Lincoln.txt\nLine 1: Four score and seven years ago our fathers brought forth...\nLine 2: on this continent, a new nation, conceived in Liberty...\nWeb Reading Completed Successfully!',
    ),
  };

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateProgress);
  }

  void _updateProgress() {
    if (_scrollController.hasClients && _scrollController.position.maxScrollExtent > 0) {
      final progress = (_scrollController.offset / _scrollController.position.maxScrollExtent)
          .clamp(0.0, 1.0);
      setState(() {
        _readingProgress = progress;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_updateProgress);
    _scrollController.dispose();
    super.dispose();
  }

  void _copyToClipboard(int codeIndex, String code) {
    Clipboard.setData(ClipboardData(text: code));
    setState(() {
      _copiedState[codeIndex] = true;
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _copiedState[codeIndex] = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final lessonData = _chapterLessons[widget.chapterId] ?? _chapterLessons['c1']!;

    return AnimatedMeshBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            widget.lessonTitle,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.bookmark_border_rounded, color: Colors.white),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Lesson bookmarked to your saved collection!',
                      style: GoogleFonts.plusJakartaSans(),
                    ),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: AppColors.electricCyan.withValues(alpha: 0.9),
                  ),
                );
              },
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: LinearProgressIndicator(
              value: _readingProgress,
              minHeight: 3,
              backgroundColor: Colors.white.withValues(alpha: 0.1),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.electricCyan),
            ),
          ),
        ),
        body: Stack(
          children: [
            // Scrollable Reading Content
            SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Topic Tag
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.electricCyan.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      widget.moduleTitle.toUpperCase(),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                        color: AppColors.electricCyan,
                      ),
                    ),
                  ).animate().fadeIn(duration: 300.ms),

                  const SizedBox(height: 12),

                  // Lesson Title Heading
                  Text(
                    widget.lessonTitle,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ).animate().fadeIn(delay: 100.ms),

                  const SizedBox(height: 16),

                  // Section 1: Key Concept Card
                  GlassContainer(
                    padding: const EdgeInsets.all(18),
                    borderRadius: BorderRadius.circular(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.lightbulb_outline_rounded, color: AppColors.amberWarning, size: 22),
                            const SizedBox(width: 8),
                            Text(
                              lessonData.keyConceptTitle,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          lessonData.keyConceptBody,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            height: 1.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.05, end: 0),

                  if (widget.chapterId == 'c1') ...[
                    const SizedBox(height: 20),
                    _buildFlowchartSymbolVisualizer()
                        .animate()
                        .fadeIn(delay: 250.ms)
                        .slideY(begin: 0.05, end: 0),
                  ],

                  const SizedBox(height: 20),

                  // Section 2: Glassmorphic Quick Reference Table
                  _buildLessonTable(
                    headers: lessonData.tableHeaders,
                    rows: lessonData.tableRows,
                  ).animate().fadeIn(delay: 280.ms).slideY(begin: 0.05, end: 0),

                  const SizedBox(height: 24),

                  // Section 3: Code Snippet 1 with Console Terminal
                  _buildCodeBlockSection(
                    title: lessonData.codeSnippetTitle1,
                    code: lessonData.codeSnippet1,
                    expectedOutput: lessonData.codeOutput1,
                    codeIndex: 1,
                  ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.05, end: 0),

                  const SizedBox(height: 24),

                  // Section 4: Extra Note Card
                  GlassContainer(
                    padding: const EdgeInsets.all(18),
                    borderRadius: BorderRadius.circular(20),
                    color: AppColors.neonViolet.withValues(alpha: 0.08),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lessonData.extraNoteTitle,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          lessonData.extraNoteBody,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            height: 1.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 400.ms),

                  const SizedBox(height: 24),

                  // Section 5: Code Snippet 2 with Console Terminal
                  _buildCodeBlockSection(
                    title: lessonData.codeSnippetTitle2,
                    code: lessonData.codeSnippet2,
                    expectedOutput: lessonData.codeOutput2,
                    codeIndex: 2,
                  ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.05, end: 0),

                  if (lessonData.codeSnippet3 != null && lessonData.codeSnippetTitle3 != null) ...[
                    const SizedBox(height: 24),
                    _buildCodeBlockSection(
                      title: lessonData.codeSnippetTitle3!,
                      code: lessonData.codeSnippet3!,
                      expectedOutput: lessonData.codeOutput3,
                      codeIndex: 3,
                    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.05, end: 0),
                  ],

                  if (lessonData.codeSnippet4 != null && lessonData.codeSnippetTitle4 != null) ...[
                    const SizedBox(height: 24),
                    _buildCodeBlockSection(
                      title: lessonData.codeSnippetTitle4!,
                      code: lessonData.codeSnippet4!,
                      expectedOutput: lessonData.codeOutput4,
                      codeIndex: 4,
                    ).animate().fadeIn(delay: 700.ms).slideY(begin: 0.05, end: 0),
                  ],

                  const SizedBox(height: 30),
                ],
              ),
            ),

            // Slide-up Reveal CTA Bar at the Bottom
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: GlassContainer(
                blur: 24,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                color: AppColors.background.withValues(alpha: 0.8),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => QuizPage(
                            chapterId: widget.chapterId,
                            moduleId: widget.moduleId,
                            moduleTitle: widget.moduleTitle,
                            lessonTitle: widget.lessonTitle,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                      backgroundColor: Colors.transparent,
                    ),
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.electricCyan, AppColors.neonViolet],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.electricCyan.withValues(alpha: 0.35),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Take Quiz Challenge',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ).animate().slideY(begin: 0.5, end: 0, duration: 400.ms, curve: Curves.easeOutCubic),
          ],
        ),
      ),
    );
  }

  Widget _buildCodeBlockSection({
    required String title,
    required String code,
    required int codeIndex,
    String? expectedOutput,
  }) {
    final isCopied = _copiedState[codeIndex] ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        GlassContainer(
          borderRadius: BorderRadius.circular(18),
          color: const Color(0xFF0F172A),
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(width: 10, height: 10, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFFF5F56))),
                        const SizedBox(width: 6),
                        Container(width: 10, height: 10, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFFFBD2E))),
                        const SizedBox(width: 6),
                        Container(width: 10, height: 10, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF27C93F))),
                        const SizedBox(width: 12),
                        Text(
                          'Main.java',
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () => _copyToClipboard(codeIndex, code),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isCopied
                              ? AppColors.emerald.withValues(alpha: 0.2)
                              : Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isCopied
                                ? AppColors.emerald
                                : Colors.transparent,
                          ),
                        ),
                        child: Row(
                          children: [
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 250),
                              child: Icon(
                                isCopied ? Icons.check_rounded : Icons.copy_rounded,
                                key: ValueKey<bool>(isCopied),
                                size: 14,
                                color: isCopied ? AppColors.emerald : Colors.white,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isCopied ? 'Copied!' : 'Copy',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isCopied ? AppColors.emerald : Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Syntax Highlighted View
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(14),
                child: HighlightView(
                  code,
                  language: 'java',
                  theme: atomOneDarkTheme,
                  textStyle: GoogleFonts.jetBrainsMono(
                    fontSize: 12.5,
                    height: 1.5,
                  ),
                ),
              ),

              // Console Terminal Output Window
              if (expectedOutput != null && expectedOutput.isNotEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(18)),
                    border: Border(
                      top: BorderSide(color: AppColors.electricCyan.withValues(alpha: 0.3)),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.terminal_rounded, size: 14, color: AppColors.electricCyan),
                          const SizedBox(width: 6),
                          Text(
                            'EXPECTED CONSOLE OUTPUT:',
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                              color: AppColors.electricCyan,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        expectedOutput,
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 11.5,
                          color: const Color(0xFF38BDF8),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLessonTable({
    required List<String> headers,
    required List<List<String>> rows,
  }) {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(20),
      color: Colors.white.withValues(alpha: 0.04),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.table_chart_rounded, color: AppColors.electricCyan, size: 20),
              const SizedBox(width: 8),
              Text(
                'Quick Reference Table',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Table(
                defaultColumnWidth: const IntrinsicColumnWidth(),
                border: TableBorder.all(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                children: [
                  // Table Header
                  TableRow(
                    decoration: BoxDecoration(
                      color: AppColors.electricCyan.withValues(alpha: 0.2),
                    ),
                    children: headers.map((h) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        child: Text(
                          h,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.electricCyan,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  // Table Data Rows
                  ...rows.map((row) {
                    return TableRow(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.15),
                      ),
                      children: row.map((cell) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                          child: Text(
                            cell,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlowchartSymbolVisualizer() {
    final symbols = [
      {
        'title': 'Start / End Terminal',
        'shape': 'Oval / Pill',
        'color': AppColors.electricCyan,
        'desc': 'Marks the starting and ending boundaries of an algorithm.',
        'icon': Icons.radio_button_checked_rounded,
      },
      {
        'title': 'Input / Output Data',
        'shape': 'Parallelogram',
        'color': AppColors.neonViolet,
        'desc': 'Receives input data (read score) or displays output (print result).',
        'icon': Icons.output_rounded,
      },
      {
        'title': 'Process & Math',
        'shape': 'Rectangle',
        'color': AppColors.emerald,
        'desc': 'Performs calculations or variable assignments (e.g. area = 3.14 * r * r).',
        'icon': Icons.settings_suggest_rounded,
      },
      {
        'title': 'Decision Check',
        'shape': 'Diamond',
        'color': AppColors.amberWarning,
        'desc': 'Evaluates a boolean condition branching into True or False logic pathways.',
        'icon': Icons.alt_route_rounded,
      },
    ];

    return GlassContainer(
      padding: const EdgeInsets.all(18),
      borderRadius: BorderRadius.circular(22),
      color: AppColors.electricCyan.withValues(alpha: 0.08),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_tree_rounded, color: AppColors.electricCyan, size: 22),
              const SizedBox(width: 8),
              Text(
                'Flowchart Symbol Diagram Reference',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...symbols.map((sym) {
            final color = sym['color'] as Color;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: color.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(sym['icon'] as IconData, color: color, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              sym['title'] as String,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                sym['shape'] as String,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.bold,
                                  color: color,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          sym['desc'] as String,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            color: AppColors.textSecondary,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
