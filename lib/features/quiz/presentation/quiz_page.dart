import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/models/user_progress_model.dart';
import '../../../core/providers/syllabus_provider.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/widgets/animated_mesh_background.dart';
import '../../../core/widgets/glass_container.dart';
import '../../result/presentation/result_page.dart';

class QuizQuestion {
  final String questionText;
  final List<String> options;
  final int correctOptionIndex;
  final String explanation;

  const QuizQuestion({
    required this.questionText,
    required this.options,
    required this.correctOptionIndex,
    required this.explanation,
  });
}

class QuizPage extends StatefulWidget {
  final String chapterId;
  final String moduleId;
  final String moduleTitle;
  final String lessonTitle;

  const QuizPage({
    super.key,
    required this.chapterId,
    required this.moduleId,
    required this.moduleTitle,
    required this.lessonTitle,
  });

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  int _score = 0;
  int? _selectedOptionIndex;
  bool _isAnswered = false;

  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  // 90 Comprehensive Quiz Questions (10 per chapter)
  static final Map<String, List<QuizQuestion>> _chapterQuestions = {
    // CHAPTER 1: Algorithm & Problem Solving in Java (10 Questions)
    'c1': const [
      QuizQuestion(
        questionText: '1. What is an Algorithm in Java programming?',
        options: [
          'A physical hardware component inside a computer.',
          'A finite, step-by-step logic procedure designed to solve a problem.',
          'A database query language.',
          'A graphical user interface layout.',
        ],
        correctOptionIndex: 1,
        explanation: 'An algorithm is a well-defined sequence of computational steps that takes inputs and produces outputs.',
      ),
      QuizQuestion(
        questionText: '2. In flowcharts, which geometric shape represents an Input or Output operation?',
        options: ['Rectangle', 'Oval / Pill', 'Parallelogram', 'Diamond'],
        correctOptionIndex: 2,
        explanation: 'A Parallelogram is the standard flowchart symbol used for input (e.g. read user input) and output (e.g. print result).',
      ),
      QuizQuestion(
        questionText: '3. Which flowchart symbol represents a Decision or Conditional check?',
        options: ['Diamond', 'Rectangle', 'Circle', 'Parallelogram'],
        correctOptionIndex: 0,
        explanation: 'A Diamond symbol branches execution into True or False pathways based on a boolean condition check.',
      ),
      QuizQuestion(
        questionText: '4. What shape represents a Process or Calculation step in a flowchart?',
        options: ['Rectangle', 'Oval', 'Parallelogram', 'Triangle'],
        correctOptionIndex: 0,
        explanation: 'A Rectangle symbol represents computational processes, data assignments, or mathematical calculations.',
      ),
      QuizQuestion(
        questionText: '5. Which symbol represents the Start or End of a flowchart?',
        options: ['Oval / Terminal Pill', 'Diamond', 'Rectangle', 'Hexagon'],
        correctOptionIndex: 0,
        explanation: 'An Oval (or rounded terminal pill) marks the starting and ending points of a flowchart algorithm.',
      ),
      QuizQuestion(
        questionText: '6. What is Pseudocode?',
        options: [
          'Compiled Java machine code.',
          'Informal, human-readable algorithm logic written in plain text.',
          'An encrypted security token.',
          'A hardware driver file.',
        ],
        correctOptionIndex: 1,
        explanation: 'Pseudocode outlines algorithm logic in plain human language without strict programming language syntax.',
      ),
      QuizQuestion(
        questionText: '7. Which property is MANDATORY for a valid computer algorithm?',
        options: [
          'It must run infinitely without stopping.',
          'Finiteness — it must execute a finite number of steps and terminate.',
          'It must require at least 16GB RAM.',
          'It must use a database connection.',
        ],
        correctOptionIndex: 1,
        explanation: 'Finiteness ensures that an algorithm always stops after completing a countable number of execution steps.',
      ),
      QuizQuestion(
        questionText: '8. What is the first phase in solving a software programming problem?',
        options: [
          'Compiling Java bytecode.',
          'Analyzing and understanding the problem requirements.',
          'Deploying to production server.',
          'Buying computer hardware.',
        ],
        correctOptionIndex: 1,
        explanation: 'Understanding the problem inputs, expected outputs, and constraints must precede algorithm design.',
      ),
      QuizQuestion(
        questionText: '9. In flowcharting, what do directional arrows (flowlines) indicate?',
        options: [
          'The physical speed of the CPU processor.',
          'The order and sequence of execution steps.',
          'The amount of RAM memory allocated.',
          'The network download bandwidth.',
        ],
        correctOptionIndex: 1,
        explanation: 'Flowlines (arrows) show the exact sequence and directional path of execution from one step to the next.',
      ),
      QuizQuestion(
        questionText: '10. What is the primary purpose of writing an algorithm before coding in Java?',
        options: [
          'To satisfy compiler requirements.',
          'To plan problem logic clearly and reduce logical bugs before writing code.',
          'To speed up CPU clock speed.',
          'To compress file sizes.',
        ],
        correctOptionIndex: 1,
        explanation: 'Algorithm planning structures logic clearly, preventing structural bugs before writing code in Java.',
      ),
    ],

    // CHAPTER 2: Variable and Constant in Java (10 Questions)
    'c2': const [
      QuizQuestion(
        questionText: '1. Which keyword in Java declares a Constant variable whose value cannot be reassigned?',
        options: ['static', 'final', 'const', 'immutable'],
        correctOptionIndex: 1,
        explanation: 'The "final" keyword prevents a variable from being reassigned after its initial value assignment.',
      ),
      QuizQuestion(
        questionText: '2. How many bits of memory does a primitive "int" data type occupy in Java?',
        options: ['8 bits', '16 bits', '32 bits', '64 bits'],
        correctOptionIndex: 2,
        explanation: 'In Java, a primitive "int" is a 32-bit signed integer storing values from -2^31 to 2^31-1.',
      ),
      QuizQuestion(
        questionText: '3. Which Java data type is best suited for high-precision floating decimal values?',
        options: ['int', 'float', 'double', 'short'],
        correctOptionIndex: 2,
        explanation: '"double" is a 64-bit double-precision floating point primitive in Java, providing high decimal precision.',
      ),
      QuizQuestion(
        questionText: '4. What is the default value of an uninitialized primitive boolean field in Java?',
        options: ['true', 'false', '0', 'null'],
        correctOptionIndex: 1,
        explanation: 'Java automatically initializes uninitialized instance/class level boolean variables to false.',
      ),
      QuizQuestion(
        questionText: '5. Which syntax correctly declares a constant double value in Java?',
        options: [
          'final double PI = 3.14159;',
          'const double PI = 3.14159;',
          'double final PI = 3.14159;',
          'static PI = 3.14159;',
        ],
        correctOptionIndex: 0,
        explanation: 'Syntax: "final double VAR_NAME = value;" declares a final double constant in Java.',
      ),
      QuizQuestion(
        questionText: '6. What is the recommended naming convention for Java constants?',
        options: ['camelCase', 'ALL_CAPS_WITH_UNDERSCORES', 'kebab-case', 'PascalCase'],
        correctOptionIndex: 1,
        explanation: 'Java clean code style guidelines mandate UPPERCASE words separated by underscores for constants (e.g. MAX_USERS).',
      ),
      QuizQuestion(
        questionText: '7. What happens if you try to reassign a value to a final variable: final int MAX = 100; MAX = 200;?',
        options: [
          'The value changes to 200 quietly.',
          'A compilation error occurs: "cannot assign a value to final variable MAX".',
          'The program crashes at runtime.',
          'MAX becomes 300.',
        ],
        correctOptionIndex: 1,
        explanation: 'Reassigning a final variable results in a compile-time error enforced by the Java compiler.',
      ),
      QuizQuestion(
        questionText: '8. How many bits does a "char" primitive data type occupy in Java?',
        options: ['8 bits', '16 bits', '32 bits', '64 bits'],
        correctOptionIndex: 1,
        explanation: 'Java "char" is a 16-bit single Unicode character data type.',
      ),
      QuizQuestion(
        questionText: '9. What is the result of casting a double to an int: int x = (int) 9.87;?',
        options: ['9.87', '10', '9', 'Error'],
        correctOptionIndex: 2,
        explanation: 'Narrowing type casting from double to int truncates (discards) the fractional decimal part, resulting in 9.',
      ),
      QuizQuestion(
        questionText: '10. Which primitive data type consumes only 1 byte (8 bits) of memory in Java?',
        options: ['byte', 'short', 'char', 'int'],
        correctOptionIndex: 0,
        explanation: 'The "byte" primitive is an 8-bit signed integer storing values from -128 to 127.',
      ),
    ],

    // CHAPTER 3: Input and Output Data in Java (10 Questions)
    'c3': const [
      QuizQuestion(
        questionText: '1. Which Java utility class is commonly used to read Input Data from the console keyboard?',
        options: ['System.out', 'Scanner', 'Printer', 'FileReader'],
        correctOptionIndex: 1,
        explanation: 'java.util.Scanner parses primitive types and strings using regular expressions from System.in.',
      ),
      QuizQuestion(
        questionText: '2. Which System method prints text AND moves the console cursor to the next line?',
        options: ['System.out.print()', 'System.out.println()', 'System.out.write()', 'System.out.append()'],
        correctOptionIndex: 1,
        explanation: 'println() appends a newline character (\n) after outputting the specified text.',
      ),
      QuizQuestion(
        questionText: '3. Which import statement is required at the top of a Java file to use Scanner?',
        options: [
          'import java.io.Scanner;',
          'import java.util.Scanner;',
          'import java.net.Scanner;',
          'import java.lang.Scanner;',
        ],
        correctOptionIndex: 1,
        explanation: 'Scanner is located in the java.util utility package.',
      ),
      QuizQuestion(
        questionText: '4. Which Scanner method reads an entire line of text input including spaces?',
        options: ['nextInt()', 'nextLine()', 'next()', 'nextDouble()'],
        correctOptionIndex: 1,
        explanation: 'nextLine() advances the scanner past the current line and returns the full input string.',
      ),
      QuizQuestion(
        questionText: '5. Which Scanner method reads only the next single space-delimited word?',
        options: ['nextLine()', 'next()', 'nextWord()', 'readString()'],
        correctOptionIndex: 1,
        explanation: 'next() reads and returns the next single token (word) up to whitespace.',
      ),
      QuizQuestion(
        questionText: '6. Why is it important to call scanner.close() when finished reading input?',
        options: [
          'To delete the Java source file.',
          'To release underlying system resource handles and prevent resource leaks.',
          'To clear terminal output colors.',
          'To restart the operating system.',
        ],
        correctOptionIndex: 1,
        explanation: 'Closing Scanner releases underlying input streams and system resource handles.',
      ),
      QuizQuestion(
        questionText: '7. Which method allows formatted text output using specifiers like %d and %s in Java?',
        options: ['System.out.print()', 'System.out.printf()', 'System.out.formatln()', 'System.out.log()'],
        correctOptionIndex: 1,
        explanation: 'System.out.printf() formats strings using specifiers (%d for integers, %s for strings, %f for decimals).',
      ),
      QuizQuestion(
        questionText: '8. What happens if a user inputs alphabetical text when scanner.nextInt() is called?',
        options: [
          'It automatically converts letters to numbers.',
          'An InputMismatchException is thrown at runtime.',
          'The value becomes 0.',
          'The program ignores the input.',
        ],
        correctOptionIndex: 1,
        explanation: 'Entering non-integer input when calling nextInt() throws java.util.InputMismatchException.',
      ),
      QuizQuestion(
        questionText: '9. What does System.in represent in Java input operations?',
        options: [
          'The standard output display stream.',
          'The standard input stream (keyboard console).',
          'An external database connection.',
          'A graphics rendering window.',
        ],
        correctOptionIndex: 1,
        explanation: 'System.in is the InputStream connected to standard keyboard console input.',
      ),
      QuizQuestion(
        questionText: '10. How do you print text without adding a newline at the end in Java?',
        options: ['System.out.print()', 'System.out.println()', 'System.out.noNewLine()', 'System.out.raw()'],
        correctOptionIndex: 0,
        explanation: 'System.out.print() outputs text leaving the cursor on the same line.',
      ),
    ],

    // CHAPTER 4: Operator and Arithmetic Expression (10 Questions)
    'c4': const [
      QuizQuestion(
        questionText: '1. What is the result of the Modulus expression: 19 % 5 in Java?',
        options: ['3', '4', '3.8', '0'],
        correctOptionIndex: 1,
        explanation: '19 divided by 5 is 3 with a remainder of 4. Modulus (%) returns the remainder.',
      ),
      QuizQuestion(
        questionText: '2. In the arithmetic expression: int val = 10 + 4 * 2; what is the value of val?',
        options: ['28', '18', '24', '14'],
        correctOptionIndex: 1,
        explanation: 'Multiplication (*) has higher precedence than addition (+): 4 * 2 = 8, then 10 + 8 = 18.',
      ),
      QuizQuestion(
        questionText: '3. What is the value of "y" after executing: int x = 5; int y = ++x;?',
        options: ['5', '6', '4', '0'],
        correctOptionIndex: 1,
        explanation: 'Pre-increment (++x) increments x to 6 first, then assigns 6 to y.',
      ),
      QuizQuestion(
        questionText: '4. What is the value of "y" after executing: int x = 5; int y = x++;?',
        options: ['5', '6', '4', '0'],
        correctOptionIndex: 0,
        explanation: 'Post-increment (x++) assigns the original value 5 to y first, then increments x to 6.',
      ),
      QuizQuestion(
        questionText: '5. What happens during integer division in Java: int result = 9 / 2;?',
        options: ['4.5', '4', '5', 'ArithmeticException'],
        correctOptionIndex: 1,
        explanation: 'Dividing two integers in Java truncates (discards) the fractional decimal part, producing integer 4.',
      ),
      QuizQuestion(
        questionText: '6. What does the compound operator assignment "x += 8;" do?',
        options: ['x = 8', 'x = x + 8', 'x == 8', 'x = x * 8'],
        correctOptionIndex: 1,
        explanation: '"x += 8" is shorthand syntax equivalent to "x = x + 8".',
      ),
      QuizQuestion(
        questionText: '7. What exception is thrown when dividing an integer by zero: int x = 10 / 0;?',
        options: [
          'NullPointerException',
          'ArithmeticException',
          'NumberFormatException',
          'IllegalArgumentException',
        ],
        correctOptionIndex: 1,
        explanation: 'Integer division by zero throws java.lang.ArithmeticException: / by zero at runtime.',
      ),
      QuizQuestion(
        questionText: '8. What is the result of the expression: 25 % 7?',
        options: ['3', '4', '5', '1'],
        correctOptionIndex: 1,
        explanation: '25 divided by 7 is 3 with remainder 4 (7 * 3 = 21, 25 - 21 = 4).',
      ),
      QuizQuestion(
        questionText: '9. Which operator evaluates equality comparison between two primitive values in Java?',
        options: ['=', '==', '===', 'equals()'],
        correctOptionIndex: 1,
        explanation: 'The relational operator "==" checks if two primitive values are equal.',
      ),
      QuizQuestion(
        questionText: '10. In Java arithmetic, which operator has the highest precedence?',
        options: ['+ (Addition)', '* (Multiplication)', 'Parentheses ()', '= (Assignment)'],
        correctOptionIndex: 2,
        explanation: 'Parentheses () override standard precedence and are evaluated first in expressions.',
      ),
    ],

    // CHAPTER 5: Selection Statements in Java (10 Questions)
    'c5': const [
      QuizQuestion(
        questionText: '1. Which Selection construct executes a block of code only when a boolean condition is true?',
        options: ['while loop', 'if statement', 'for loop', 'do-while loop'],
        correctOptionIndex: 1,
        explanation: 'An if statement tests a condition and runs its code block if the condition is true.',
      ),
      QuizQuestion(
        questionText: '2. What is the correct syntax for the Java Ternary Selection Operator?',
        options: ['condition ? val1 : val2', 'if ? val1 : val2', 'condition -> val1', 'case ? val1'],
        correctOptionIndex: 0,
        explanation: 'Syntax: "condition ? valueIfTrue : valueIfFalse" provides concise conditional selection.',
      ),
      QuizQuestion(
        questionText: '3. In traditional switch statements, what statement prevents fall-through execution to subsequent cases?',
        options: ['continue', 'break', 'exit', 'stop'],
        correctOptionIndex: 1,
        explanation: 'The break statement terminates switch execution and jumps out of the switch block.',
      ),
      QuizQuestion(
        questionText: '4. What is a key advantage of modern Java Arrow Switch Syntax ("case A -> ...")?',
        options: [
          'It automatically converts variables to upper case.',
          'It prevents fall-through without requiring "break" statements.',
          'It forces all cases to return numbers.',
          'It deletes unused imports.',
        ],
        correctOptionIndex: 1,
        explanation: 'Arrow switch syntax prevents accidental fall-through between cases without needing break statements.',
      ),
      QuizQuestion(
        questionText: '5. In an if-else-if ladder, when does the final optional "else" block execute?',
        options: [
          'When all preceding if / else-if conditions evaluate to false.',
          'Always before the first if.',
          'Only when an exception occurs.',
          'On every single iteration.',
        ],
        correctOptionIndex: 0,
        explanation: 'The fallback else block runs only if none of the preceding if or else-if conditions evaluate to true.',
      ),
      QuizQuestion(
        questionText: '6. What does the logical AND operator (&&) evaluate in a selection statement?',
        options: [
          'Returns true if AT LEAST ONE condition is true.',
          'Returns true ONLY IF BOTH conditions are true.',
          'Inverts a boolean value.',
          'Compares double values.',
        ],
        correctOptionIndex: 1,
        explanation: 'Logical AND (&&) returns true only if both left and right expressions are true.',
      ),
      QuizQuestion(
        questionText: '7. What does the logical OR operator (||) evaluate?',
        options: [
          'Returns true if AT LEAST ONE of the conditions is true.',
          'Returns true only if both conditions are true.',
          'Performs integer multiplication.',
          'Checks if values are null.',
        ],
        correctOptionIndex: 0,
        explanation: 'Logical OR (||) returns true if either the left or right expression is true.',
      ),
      QuizQuestion(
        questionText: '8. What is short-circuit evaluation in Java logical operations (&&, ||)?',
        options: [
          'Stopping evaluation as soon as the overall boolean outcome is guaranteed.',
          'Crashing the JVM on invalid input.',
          'Skipping variable declarations.',
          'Converting integers to booleans.',
        ],
        correctOptionIndex: 0,
        explanation: 'Short-circuiting skips evaluating the second condition if the first condition determines the total result.',
      ),
      QuizQuestion(
        questionText: '9. Which data types can be evaluated in a Java switch statement?',
        options: [
          'int, char, String, enum, byte, short',
          'double and float only',
          'boolean only',
          'ArrayList only',
        ],
        correctOptionIndex: 0,
        explanation: 'Java switch supports byte, short, char, int, String, and enum types (not float or double).',
      ),
      QuizQuestion(
        questionText: '10. In a switch statement, when is the "default" case executed?',
        options: [
          'When no matching case constant is found.',
          'Always first before any case.',
          'Only when an exception is thrown.',
          'Never.',
        ],
        correctOptionIndex: 0,
        explanation: 'The default case acts as a catch-all when no case constants match the evaluated expression.',
      ),
    ],

    // CHAPTER 6: Looping Constructs in Java (10 Questions)
    'c6': const [
      QuizQuestion(
        questionText: '1. Which Java loop construct is guaranteed to execute its body at least ONCE?',
        options: ['for loop', 'while loop', 'do-while loop', 'enhanced for loop'],
        correctOptionIndex: 2,
        explanation: 'do-while checks its condition at the end of the loop, guaranteeing at least one execution.',
      ),
      QuizQuestion(
        questionText: '2. How many total iterations will execute in: for (int i = 0; i < 5; i++)?',
        options: ['4 times', '5 times', '6 times', '0 times'],
        correctOptionIndex: 1,
        explanation: 'i takes values 0, 1, 2, 3, 4 (5 total iterations).',
      ),
      QuizQuestion(
        questionText: '3. Which statement immediately terminates a loop execution?',
        options: ['continue', 'break', 'return null', 'skip'],
        correctOptionIndex: 1,
        explanation: 'break immediately exits the enclosing loop structure.',
      ),
      QuizQuestion(
        questionText: '4. Which statement skips remaining code in the current iteration and jumps to the next loop iteration?',
        options: ['continue', 'break', 'exit', 'goto'],
        correctOptionIndex: 0,
        explanation: 'continue skips the rest of the current iteration body and advances to the next loop cycle.',
      ),
      QuizQuestion(
        questionText: '5. What happens if a while loop condition is initially false: int x = 10; while(x < 5) { ... }?',
        options: [
          'The loop runs 1 time.',
          'The loop body never executes (0 times).',
          'An exception is thrown.',
          'The loop runs infinitely.',
        ],
        correctOptionIndex: 1,
        explanation: 'A while loop evaluates its condition at the start; if false, the body never runs.',
      ),
      QuizQuestion(
        questionText: '6. What is an Infinite Loop?',
        options: [
          'A loop whose test condition never becomes false.',
          'A loop that runs exactly 100 times.',
          'A loop with no variables.',
          'A loop written inside a method.',
        ],
        correctOptionIndex: 0,
        explanation: 'An infinite loop occurs when the loop condition remains true continuously without breaking.',
      ),
      QuizQuestion(
        questionText: '7. What are the three parts of a standard for loop header: for(Part1; Part2; Part3)?',
        options: [
          'Initialization; Condition; Update (Increment/Decrement)',
          'Declaration; Execution; Termination',
          'Start; Stop; Pause',
          'Input; Process; Output',
        ],
        correctOptionIndex: 0,
        explanation: 'for (initialization; boolean condition; update statement) structures counter loops cleanly.',
      ),
      QuizQuestion(
        questionText: '8. How many times will this loop execute: int i = 5; while(i > 0) { i--; }?',
        options: ['4 times', '5 times', '6 times', '0 times'],
        correctOptionIndex: 1,
        explanation: 'i starts at 5 and decrements down: 5, 4, 3, 2, 1 (5 iterations total).',
      ),
      QuizQuestion(
        questionText: '9. What is a Nested Loop in Java?',
        options: [
          'A loop placed inside the body of another loop.',
          'A loop that uses double precision variables.',
          'A loop that calls a method.',
          'A loop without brackets.',
        ],
        correctOptionIndex: 0,
        explanation: 'A nested loop is an inner loop executing completely inside each iteration of an outer loop.',
      ),
      QuizQuestion(
        questionText: '10. Which loop construct is ideal when iterating over arrays or collections without index variables?',
        options: ['Enhanced for-each loop', 'do-while loop', 'while loop', 'switch loop'],
        correctOptionIndex: 0,
        explanation: 'Enhanced for-each loop (for(Type item : collection)) provides clean iteration.',
      ),
    ],

    // CHAPTER 7: Arrays in Java (10 Questions)
    'c7': const [
      QuizQuestion(
        questionText: '1. What is the index of the first element in a Java array?',
        options: ['1', '0', '-1', 'first'],
        correctOptionIndex: 1,
        explanation: 'Java arrays are zero-indexed; the first element is accessed at index 0.',
      ),
      QuizQuestion(
        questionText: '2. How do you access the total element count of an array named "nums"?',
        options: ['nums.length', 'nums.length()', 'nums.size()', 'nums.count'],
        correctOptionIndex: 0,
        explanation: 'Array length is a public final property accessed as "nums.length" (without parentheses).',
      ),
      QuizQuestion(
        questionText: '3. What exception occurs if you access nums[5] on an array created as: int[] nums = new int[5];?',
        options: [
          'NullPointerException',
          'ArrayIndexOutOfBoundsException',
          'ClassNotFoundException',
          'ArithmeticException',
        ],
        correctOptionIndex: 1,
        explanation: 'Valid indices for size 5 are 0 to 4. Index 5 throws ArrayIndexOutOfBoundsException.',
      ),
      QuizQuestion(
        questionText: '4. How do you instantiate an integer array storing 10 elements in Java?',
        options: [
          'int[] arr = new int[10];',
          'int arr = new Array(10);',
          'int arr[10];',
          'Array<int> arr = new Array(10);',
        ],
        correctOptionIndex: 0,
        explanation: 'Syntax: "int[] arr = new int[10];" allocates a 10-element integer array.',
      ),
      QuizQuestion(
        questionText: '5. What is the default initial value of int array elements upon allocation: int[] arr = new int[5];?',
        options: ['0', 'null', '-1', '1'],
        correctOptionIndex: 0,
        explanation: 'Java automatically initializes integer array elements to 0.',
      ),
      QuizQuestion(
        questionText: '6. What is the index of the LAST element in an array named "data"?',
        options: ['data.length', 'data.length - 1', 'data.size', '10'],
        correctOptionIndex: 1,
        explanation: 'Because indexing starts at 0, the last element is at "data.length - 1".',
      ),
      QuizQuestion(
        questionText: '7. How do you declare a 2D matrix array with 3 rows and 4 columns in Java?',
        options: [
          'int[][] matrix = new int[3][4];',
          'int matrix = new int(3, 4);',
          'int[3,4] matrix;',
          'Matrix matrix = new Matrix(3,4);',
        ],
        correctOptionIndex: 0,
        explanation: 'Syntax: "int[][] matrix = new int[rows][cols];" declares a 2D array.',
      ),
      QuizQuestion(
        questionText: '8. Which syntax demonstrates array literal initialization in Java?',
        options: [
          'int[] arr = {10, 20, 30};',
          'int[] arr = (10, 20, 30);',
          'int[] arr = [10, 20, 30];',
          'int arr = {10, 20, 30};',
        ],
        correctOptionIndex: 0,
        explanation: 'Curly braces {val1, val2, val3} initialize array elements literally.',
      ),
      QuizQuestion(
        questionText: '9. What happens if you try to change an array size after creation: int[] arr = new int[5];?',
        options: [
          'Array size is fixed at creation and cannot be resized.',
          'Array size grows automatically.',
          'Array size shrinks automatically.',
          'Compiler resizes it to 10.',
        ],
        correctOptionIndex: 0,
        explanation: 'Java arrays have a fixed length once created in memory.',
      ),
      QuizQuestion(
        questionText: '10. Which loop is designed to cleanly iterate through array elements without manual index counters?',
        options: ['Enhanced for-each loop', 'while loop', 'do-while loop', 'switch loop'],
        correctOptionIndex: 0,
        explanation: 'Enhanced for-each syntax (for(int num : arr)) iterates sequentially through elements cleanly.',
      ),
    ],

    // CHAPTER 8: Methods in Java (10 Questions)
    'c8': const [
      QuizQuestion(
        questionText: '1. Which keyword indicates a Java method does NOT return any value to the caller?',
        options: ['null', 'void', 'empty', 'static'],
        correctOptionIndex: 1,
        explanation: 'The return type "void" specifies that a method completes execution without returning a value.',
      ),
      QuizQuestion(
        questionText: '2. What is a Method Parameter in Java?',
        options: [
          'A global variable declared in main.',
          'A variable in method declaration that accepts values passed by caller arguments.',
          'A compiler setting.',
          'A project configuration property.',
        ],
        correctOptionIndex: 1,
        explanation: 'Parameters are variables listed in method signature accepting argument values passed during invocation.',
      ),
      QuizQuestion(
        questionText: '3. Which keyword allows a method to be called directly without instantiating a class object?',
        options: ['static', 'final', 'public', 'void'],
        correctOptionIndex: 0,
        explanation: 'Static methods belong to the class itself and can be invoked directly (e.g. Math.max()).',
      ),
      QuizQuestion(
        questionText: '4. What is Method Overloading in Java?',
        options: [
          'Writing methods in different languages.',
          'Multiple methods in the same class sharing the same name but having different parameter signatures.',
          'Running a method in an infinite loop.',
          'Overriding parent class methods.',
        ],
        correctOptionIndex: 1,
        explanation: 'Method Overloading allows multiple methods with identical names but different parameter lists.',
      ),
      QuizQuestion(
        questionText: '5. Which statement passes a calculated result value back to the caller of a non-void method?',
        options: ['return', 'output', 'send', 'yield'],
        correctOptionIndex: 0,
        explanation: 'The "return" statement passes a value back and exits method execution.',
      ),
      QuizQuestion(
        questionText: '6. Are primitive parameters in Java passed by Value or by Reference?',
        options: [
          'Pass-by-value (a copy of the primitive argument value is passed).',
          'Pass-by-reference.',
          'Pass-by-pointer.',
          'Pass-by-name.',
        ],
        correctOptionIndex: 0,
        explanation: 'Java passes all arguments strictly by value (copying primitive values into parameters).',
      ),
      QuizQuestion(
        questionText: '7. What constitutes a Method Signature in Java?',
        options: [
          'Method Name and Parameter List (types and order).',
          'Method Return Type and variable names.',
          'Class name and project folder.',
          'Method access modifier only.',
        ],
        correctOptionIndex: 0,
        explanation: 'A Method Signature consists of the method name and its ordered parameter type list.',
      ),
      QuizQuestion(
        questionText: '8. What is Recursion in Java programming?',
        options: [
          'A method calling itself to solve smaller instances of a problem.',
          'A loop running in reverse.',
          'A syntax error.',
          'Importing external libraries.',
        ],
        correctOptionIndex: 0,
        explanation: 'Recursion is a technique where a method invokes itself until reaching a base termination case.',
      ),
      QuizQuestion(
        questionText: '9. What happens if a non-void method lacks a return statement?',
        options: [
          'A compilation error occurs: "missing return statement".',
          'It returns 0 automatically.',
          'It returns null automatically.',
          'The JVM crashes.',
        ],
        correctOptionIndex: 0,
        explanation: 'Methods declaring a non-void return type MUST return a value matching that type on all paths.',
      ),
      QuizQuestion(
        questionText: '10. Which access modifier makes a method accessible from any other class in Java?',
        options: ['public', 'private', 'protected', 'default'],
        correctOptionIndex: 0,
        explanation: 'The "public" access modifier grants access to the method from any class across packages.',
      ),
    ],

    // CHAPTER 9: File Input & Output in Java (10 Questions)
    'c9': const [
      QuizQuestion(
        questionText: '1. Which class in java.io represents file path references and checks file existence on disk?',
        options: ['File', 'Scanner', 'Printer', 'Stream'],
        correctOptionIndex: 0,
        explanation: 'java.io.File represents file and directory pathnames on the filesystem.',
      ),
      QuizQuestion(
        questionText: '2. Which class in java.io provides println() methods for writing formatted text data to files?',
        options: ['PrintWriter', 'Scanner', 'FileReader', 'BufferedReader'],
        correctOptionIndex: 0,
        explanation: 'PrintWriter provides formatted text writing methods like println() and printf() for files.',
      ),
      QuizQuestion(
        questionText: '3. Which checked exception must be handled or declared when performing file I/O operations in Java?',
        options: ['IOException', 'NullPointerException', 'ArithmeticException', 'IndexException'],
        correctOptionIndex: 0,
        explanation: 'File operations throw checked IOException (or FileNotFoundException) when files are inaccessible.',
      ),
      QuizQuestion(
        questionText: '4. How do you read a text file line-by-line using Scanner in Java?',
        options: [
          'while(scanner.hasNextLine()) { String line = scanner.nextLine(); }',
          'for(int i=0; i<file; i++) { read(); }',
          'scanner.readAllLines();',
          'File.readAll();',
        ],
        correctOptionIndex: 0,
        explanation: 'hasNextLine() checks if more lines exist, and nextLine() reads each line sequentially.',
      ),
      QuizQuestion(
        questionText: '5. Why is it crucial to call writer.close() after writing data to a file stream?',
        options: [
          'To flush remaining buffered data out to disk and release OS file locks.',
          'To delete the file from hard drive.',
          'To format the hard drive.',
          'To rename the file extension.',
        ],
        correctOptionIndex: 0,
        explanation: 'Closing flushes buffered output to disk and releases operating system file resource locks.',
      ),
      QuizQuestion(
        questionText: '6. Which method on a File object checks if a file actually exists on the filesystem?',
        options: ['file.exists()', 'file.isReal()', 'file.check()', 'file.found()'],
        correctOptionIndex: 0,
        explanation: 'file.exists() returns true if the file or directory denoted by the pathname exists.',
      ),
      QuizQuestion(
        questionText: '7. What exception is thrown if you attempt to read a File that does not exist?',
        options: [
          'FileNotFoundException',
          'NullPointerException',
          'ClassNotFoundException',
          'ArrayException',
        ],
        correctOptionIndex: 0,
        explanation: 'Attempting to open a non-existent file for reading throws java.io.FileNotFoundException.',
      ),
      QuizQuestion(
        questionText: '8. What is the benefit of Java try-with-resources statement: try (PrintWriter writer = ...) { ... }?',
        options: [
          'It automatically closes streams when the try block finishes, preventing resource leaks.',
          'It speeds up Internet connection.',
          'It converts text to uppercase.',
          'It encrypts the file.',
        ],
        correctOptionIndex: 0,
        explanation: 'Try-with-resources automatically closes AutoCloseable resources at the end of the block.',
      ),
      QuizQuestion(
        questionText: '9. Which block in a try-catch-finally construct ALWAYS runs regardless of whether an exception occurred?',
        options: ['finally', 'catch', 'try', 'else'],
        correctOptionIndex: 0,
        explanation: 'The finally block executes unconditionally after try/catch, ideal for cleanup operations.',
      ),
      QuizQuestion(
        questionText: '10. What does file.getName() return on a java.io.File object representing "C:/docs/report.txt"?',
        options: ['"report.txt"', '"C:/docs/report.txt"', '"C:/docs"', '"txt"'],
        correctOptionIndex: 0,
        explanation: 'getName() returns the simple name of the file or directory denoted by the pathname ("report.txt").',
      ),
    ],
  };

  late List<QuizQuestion> _questions;

  @override
  void initState() {
    super.initState();

    _questions = _chapterQuestions[widget.chapterId] ?? _chapterQuestions['c1']!;

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -10.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10.0, end: 10.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10.0, end: -6.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -6.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _handleOptionSelect(int index) {
    if (_isAnswered) return;

    final question = _questions[_currentIndex];
    final isCorrect = index == question.correctOptionIndex;

    setState(() {
      _selectedOptionIndex = index;
      _isAnswered = true;
      if (isCorrect) {
        _score++;
      } else {
        _shakeController.forward(from: 0.0);
      }
    });
  }

  Future<void> _nextQuestion() async {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedOptionIndex = null;
        _isAnswered = false;
      });
    } else {
      // Complete Chapter & Unlock next chapter / module in SyllabusProvider
      context.read<SyllabusProvider>().completeChapter(widget.chapterId);

      // Async sync progress to Supabase user_progress table
      final user = SupabaseService.currentUser;
      if (user != null && SupabaseService.isInitialized) {
        await SupabaseService.saveProgress(
          UserProgressModel(
            userId: user.id,
            moduleId: widget.moduleId,
            chapterId: widget.chapterId,
            quizScore: _score,
            isCompleted: true,
          ),
        );
      }

      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 500),
            pageBuilder: (context, animation, secondaryAnimation) => ResultPage(
              score: _score,
              totalQuestions: _questions.length,
              xpEarned: _score * 25,
              moduleTitle: widget.moduleTitle,
            ),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final question = _questions[_currentIndex];
    final progress = (_currentIndex + 1) / _questions.length;

    return AnimatedMeshBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            'Quiz Challenge',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.electricCyan.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.timer_outlined, size: 16, color: AppColors.electricCyan),
                  const SizedBox(width: 4),
                  Text(
                    '${_currentIndex + 1}/${_questions.length}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.electricCyan,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Question Progress Bar
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.0, end: progress),
                duration: const Duration(milliseconds: 400),
                builder: (context, val, _) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: val,
                      minHeight: 6,
                      backgroundColor: Colors.white.withValues(alpha: 0.1),
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.electricCyan),
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              // Animated Question Container
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0.1, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: KeyedSubtree(
                  key: ValueKey<int>(_currentIndex),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Question Card
                      GlassContainer(
                        padding: const EdgeInsets.all(22),
                        borderRadius: BorderRadius.circular(24),
                        borderWidth: 1.2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'QUESTION ${_currentIndex + 1} OF ${_questions.length}',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                                color: AppColors.electricCyan,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              question.questionText,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                height: 1.4,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Options List with Immediate Feedback
                      ...List.generate(question.options.length, (optIndex) {
                        final optionText = question.options[optIndex];
                        final isSelected = _selectedOptionIndex == optIndex;
                        final isCorrect = optIndex == question.correctOptionIndex;

                        return AnimatedBuilder(
                          animation: _shakeAnimation,
                          builder: (context, child) {
                            final shakeOffset = (isSelected && !isCorrect)
                                ? _shakeAnimation.value
                                : 0.0;
                            return Transform.translate(
                              offset: Offset(shakeOffset, 0),
                              child: child,
                            );
                          },
                          child: _buildOptionTile(
                            index: optIndex,
                            text: optionText,
                            isSelected: isSelected,
                            isCorrect: isCorrect,
                            onTap: () => _handleOptionSelect(optIndex),
                          ).animate().fadeIn(delay: (100 * optIndex).ms, duration: 300.ms),
                        );
                      }),

                      // Explanation Banner if Answered
                      if (_isAnswered) ...[
                        const SizedBox(height: 20),
                        GlassContainer(
                          padding: const EdgeInsets.all(16),
                          borderRadius: BorderRadius.circular(16),
                          color: _selectedOptionIndex == question.correctOptionIndex
                              ? AppColors.emerald.withValues(alpha: 0.15)
                              : AppColors.roseError.withValues(alpha: 0.15),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                _selectedOptionIndex == question.correctOptionIndex
                                    ? Icons.check_circle_rounded
                                    : Icons.info_outline_rounded,
                                color: _selectedOptionIndex == question.correctOptionIndex
                                    ? AppColors.emerald
                                    : AppColors.roseError,
                                size: 22,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  question.explanation,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    height: 1.4,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0),

                        const SizedBox(height: 24),

                        // Next Question CTA
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _nextQuestion,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              backgroundColor: AppColors.electricCyan,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text(
                              _currentIndex < _questions.length - 1
                                  ? 'Next Question'
                                  : 'See Results',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ).animate().fadeIn(duration: 300.ms),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionTile({
    required int index,
    required String text,
    required bool isSelected,
    required bool isCorrect,
    required VoidCallback onTap,
  }) {
    Color fillColor = Colors.white.withValues(alpha: 0.06);
    Color borderColor = Colors.white.withValues(alpha: 0.12);
    Color textColor = Colors.white;

    if (_isAnswered) {
      if (isCorrect) {
        fillColor = AppColors.emerald.withValues(alpha: 0.2);
        borderColor = AppColors.emerald;
      } else if (isSelected && !isCorrect) {
        fillColor = AppColors.roseError.withValues(alpha: 0.2);
        borderColor = AppColors.roseError;
      }
    }

    final optionLabels = ['A', 'B', 'C', 'D'];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedScale(
          scale: (isSelected && isCorrect) ? 1.02 : 1.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.elasticOut,
          child: GlassContainer(
            padding: const EdgeInsets.all(16),
            borderRadius: BorderRadius.circular(18),
            color: fillColor,
            borderWidth: (isSelected || (_isAnswered && isCorrect)) ? 1.5 : 1.0,
            borderGradient: LinearGradient(
              colors: [borderColor, borderColor.withValues(alpha: 0.5)],
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: borderColor.withValues(alpha: 0.2),
                    border: Border.all(color: borderColor),
                  ),
                  child: Center(
                    child: Text(
                      optionLabels[index],
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    text,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: textColor,
                    ),
                  ),
                ),
                if (_isAnswered && isCorrect)
                  const Icon(Icons.check_circle_rounded, color: AppColors.emerald, size: 22)
                else if (_isAnswered && isSelected && !isCorrect)
                  const Icon(Icons.cancel_rounded, color: AppColors.roseError, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
