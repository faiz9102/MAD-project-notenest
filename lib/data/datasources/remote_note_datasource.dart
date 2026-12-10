import '../models/course_model.dart';
import '../models/note_model.dart';
import '../models/semester_model.dart';

/// Contract for fetching academic resources from the backend (PostgreSQL API).
abstract class RemoteNoteDataSource {
  Future<List<SemesterModel>> getSemesters();
  Future<List<CourseModel>> getCoursesBySemester(String semesterId);
  Future<List<NoteModel>> getNotesByCourse(String courseId);
  Future<List<NoteModel>> getRecentNotes();
  Future<List<NoteModel>> searchNotes(String query);
}

/// Seeded mock implementation simulating the future PostgreSQL backend.
class MockRemoteNoteDataSource implements RemoteNoteDataSource {
  MockRemoteNoteDataSource() {
    _initSeedData();
  }

  late final List<SemesterModel> _semesters;
  late final List<CourseModel> _courses;
  late List<NoteModel> _notes;

  void _initSeedData() {
    _courses = [
      // Semester 1
      const CourseModel(
        id: 'c_cs101',
        semesterId: 'sem_1',
        code: 'CS101',
        name: 'Introduction to Computing',
        department: 'Computer Science',
        noteCount: 3,
      ),
      const CourseModel(
        id: 'c_mt101',
        semesterId: 'sem_1',
        code: 'MT101',
        name: 'Calculus & Analytical Geometry',
        department: 'Mathematics',
        noteCount: 1,
      ),
      // Semester 2
      const CourseModel(
        id: 'c_cs102',
        semesterId: 'sem_2',
        code: 'CS102',
        name: 'Object-Oriented Programming',
        department: 'Computer Science',
        noteCount: 2,
      ),
      const CourseModel(
        id: 'c_cs104',
        semesterId: 'sem_2',
        code: 'CS104',
        name: 'Discrete Structures',
        department: 'Computer Science',
        noteCount: 1,
      ),
      // Semester 3
      const CourseModel(
        id: 'c_cs201',
        semesterId: 'sem_3',
        code: 'CS201',
        name: 'Data Structures & Algorithms',
        department: 'Computer Science',
        noteCount: 3,
      ),
      const CourseModel(
        id: 'c_cs203',
        semesterId: 'sem_3',
        code: 'CS203',
        name: 'Computer Organization & Assembly',
        department: 'Computer Science',
        noteCount: 1,
      ),
      // Semester 4
      const CourseModel(
        id: 'c_cs202',
        semesterId: 'sem_4',
        code: 'CS202',
        name: 'Database Systems',
        department: 'Computer Science',
        noteCount: 2,
      ),
      const CourseModel(
        id: 'c_cs204',
        semesterId: 'sem_4',
        code: 'CS204',
        name: 'Operating Systems',
        department: 'Computer Science',
        noteCount: 1,
      ),
      // Semester 5
      const CourseModel(
        id: 'c_se301',
        semesterId: 'sem_5',
        code: 'SE301',
        name: 'Software Engineering',
        department: 'Software Engineering',
        noteCount: 2,
      ),
      const CourseModel(
        id: 'c_cs305',
        semesterId: 'sem_5',
        code: 'CS305',
        name: 'Computer Networks',
        department: 'Computer Science',
        noteCount: 1,
      ),
      // Semester 6
      const CourseModel(
        id: 'c_cs302',
        semesterId: 'sem_6',
        code: 'CS302',
        name: 'Mobile Application Development',
        department: 'Computer Science',
        noteCount: 2,
      ),
      // Semester 7
      const CourseModel(
        id: 'c_ai401',
        semesterId: 'sem_7',
        code: 'AI401',
        name: 'Machine Learning Fundamentals',
        department: 'Artificial Intelligence',
        noteCount: 2,
      ),
      // Semester 8
      const CourseModel(
        id: 'c_cs499',
        semesterId: 'sem_8',
        code: 'CS499',
        name: 'Final Year Project Guidelines',
        department: 'Computer Science',
        noteCount: 1,
      ),
    ];

    _semesters = [
      SemesterModel(
        id: 'sem_1',
        number: 1,
        description: 'Foundational computing, programming logic, and calculus.',
        courseCount: _courses.where((c) => c.semesterId == 'sem_1').length,
      ),
      SemesterModel(
        id: 'sem_2',
        number: 2,
        description: 'Object-oriented design and discrete mathematics.',
        courseCount: _courses.where((c) => c.semesterId == 'sem_2').length,
      ),
      SemesterModel(
        id: 'sem_3',
        number: 3,
        description:
            'Core data structures, algorithms, and computer architecture.',
        courseCount: _courses.where((c) => c.semesterId == 'sem_3').length,
      ),
      SemesterModel(
        id: 'sem_4',
        number: 4,
        description:
            'Relational databases, SQL, and operating system internals.',
        courseCount: _courses.where((c) => c.semesterId == 'sem_4').length,
      ),
      SemesterModel(
        id: 'sem_5',
        number: 5,
        description: 'Software engineering practices and computer networking.',
        courseCount: _courses.where((c) => c.semesterId == 'sem_5').length,
      ),
      SemesterModel(
        id: 'sem_6',
        number: 6,
        description: 'Cross-platform mobile apps, state management, and UX.',
        courseCount: _courses.where((c) => c.semesterId == 'sem_6').length,
      ),
      SemesterModel(
        id: 'sem_7',
        number: 7,
        description: 'Machine learning, neural networks, and electives.',
        courseCount: _courses.where((c) => c.semesterId == 'sem_7').length,
      ),
      SemesterModel(
        id: 'sem_8',
        number: 8,
        description: 'Capstone project documentation and research seminars.',
        courseCount: _courses.where((c) => c.semesterId == 'sem_8').length,
      ),
    ];

    _notes = [
      NoteModel(
        id: 'n_1',
        courseId: 'c_cs101',
        semesterId: 'sem_1',
        courseCode: 'CS101',
        title: 'Binary Systems & Logic Gates Summary',
        description: 'Concise lecture notes covering binary arithmetic, two\'s complement, and basic Boolean logic gates.',
        fileName: 'CS101_Binary_Logic.pdf',
        fileType: NoteFileType.pdf,
        fileSizeLabel: '1.4 MB',
        authorName: 'Dr. Ayesha Khan',
        uploadedAt: DateTime(2026, 11, 20),
        previewContent:
            '# Binary Systems & Logic Gates\n\n'
            '1. Number Systems: Decimal (Base-10), Binary (Base-2), Hexadecimal (Base-16).\n'
            '2. Two\'s Complement: Invert all bits and add 1 to represent negative signed integers.\n'
            '3. Logic Gates:\n'
            '   - AND: Output is 1 only when all inputs are 1.\n'
            '   - OR: Output is 1 when at least one input is 1.\n'
            '   - XOR: Output is 1 when inputs differ.\n'
            '   - NAND & NOR: Universal gates capable of implementing any Boolean function.',
      ),
      NoteModel(
        id: 'n_2',
        courseId: 'c_cs101',
        semesterId: 'sem_1',
        courseCode: 'CS101',
        title: 'Week 3: Algorithms & Flowcharts',
        description: 'Slide deck explaining pseudocode conventions, loops, and flowchart symbols.',
        fileName: 'CS101_Flowcharts_W3.pptx',
        fileType: NoteFileType.pptx,
        fileSizeLabel: '3.1 MB',
        authorName: 'Prof. Bilal Ahmed',
        uploadedAt: DateTime(2026, 11, 22),
        previewContent:
            '# Algorithms & Flowcharts\n\n'
            '- Oval: Start / End terminal\n'
            '- Parallelogram: Input / Output\n'
            '- Rectangle: Process / Computation\n'
            '- Diamond: Decision / Branching condition\n\n'
            'Tip: Always trace edge cases (empty input, zero, negative numbers) before coding.',
      ),
      NoteModel(
        id: 'n_3',
        courseId: 'c_mt101',
        semesterId: 'sem_1',
        courseCode: 'MT101',
        title: 'Limits & Derivatives Formula Sheet',
        description: 'Single-page cheat sheet for differentiation rules, chain rule, and standard limits.',
        fileName: 'MT101_Derivatives_Sheet.pdf',
        fileType: NoteFileType.pdf,
        fileSizeLabel: '820 KB',
        authorName: 'Dr. Tariq Mehmood',
        uploadedAt: DateTime(2026, 11, 15),
        previewContent:
            '# Limits & Derivatives Formula Sheet\n\n'
            '- Power Rule: d/dx (x^n) = n * x^(n-1)\n'
            '- Product Rule: (fg)\' = f\'g + fg\'\n'
            '- Quotient Rule: (f/g)\' = (f\'g - fg\') / g^2\n'
            '- Chain Rule: d/dx f(g(x)) = f\'(g(x)) * g\'(x)\n'
            '- Standard Limit: lim(x->0) sin(x)/x = 1',
      ),
      NoteModel(
        id: 'n_4',
        courseId: 'c_cs102',
        semesterId: 'sem_2',
        courseCode: 'CS102',
        title: 'Four Pillars of OOP Explained',
        description: 'Detailed guide to Encapsulation, Abstraction, Inheritance, and Polymorphism with code examples.',
        fileName: 'CS102_OOP_Pillars.md',
        fileType: NoteFileType.md,
        fileSizeLabel: '45 KB',
        authorName: 'Sara Malik',
        uploadedAt: DateTime(2026, 11, 25),
        previewContent:
            '# Four Pillars of Object-Oriented Programming\n\n'
            '1. Encapsulation: Bundling data and methods while restricting direct access.\n'
            '2. Abstraction: Hiding complex implementation details behind clean interfaces.\n'
            '3. Inheritance: Reusing and extending behavior from parent classes.\n'
            '4. Polymorphism: Allowing one interface to represent different underlying forms.',
      ),
      NoteModel(
        id: 'n_5',
        courseId: 'c_cs102',
        semesterId: 'sem_2',
        courseCode: 'CS102',
        title: 'SOLID Principles Lab Handout',
        description: 'Practical refactoring exercises for Single Responsibility and Dependency Inversion.',
        fileName: 'CS102_SOLID_Lab.docx',
        fileType: NoteFileType.docx,
        fileSizeLabel: '640 KB',
        authorName: 'Sara Malik',
        uploadedAt: DateTime(2026, 11, 26),
        previewContent:
            '# SOLID Principles\n\n'
            '- S: Single Responsibility Principle\n'
            '- O: Open/Closed Principle\n'
            '- L: Liskov Substitution Principle\n'
            '- I: Interface Segregation Principle\n'
            '- D: Dependency Inversion Principle',
      ),
      NoteModel(
        id: 'n_6',
        courseId: 'c_cs104',
        semesterId: 'sem_2',
        courseCode: 'CS104',
        title: 'Graph Theory & Trees Revision',
        description:
            'BFS, DFS, spanning trees, and Eulerian/Hamiltonian path notes.',
        fileName: 'CS104_Graph_Theory.pdf',
        fileType: NoteFileType.pdf,
        fileSizeLabel: '2.1 MB',
        authorName: 'Dr. Nadia Hussain',
        uploadedAt: DateTime(2026, 11, 18),
        previewContent:
            '# Graph Theory & Trees\n\n'
            '- A tree with N vertices has exactly N - 1 edges.\n'
            '- BFS uses a Queue and finds shortest paths in unweighted graphs.\n'
            '- DFS uses a Stack (or recursion) and is ideal for cycle detection & topological sort.',
      ),
      NoteModel(
        id: 'n_7',
        courseId: 'c_cs201',
        semesterId: 'sem_3',
        courseCode: 'CS201',
        title: 'Trees, AVL Rotations & Heaps',
        description: 'Step-by-step diagrams for LL, RR, LR, RL rotations and min-heapify.',
        fileName: 'CS201_AVL_Heaps.pdf',
        fileType: NoteFileType.pdf,
        fileSizeLabel: '2.8 MB',
        authorName: 'Dr. Usman Ali',
        uploadedAt: DateTime(2026, 11, 28),
        previewContent:
            '# AVL Trees & Binary Heaps\n\n'
            '- Balance Factor = height(left) - height(right), must be in {-1, 0, +1}.\n'
            '- Heap Insert: O(log n) via bubble-up.\n'
            '- Build Heap: O(n) bottom-up heapify.',
      ),
      NoteModel(
        id: 'n_8',
        courseId: 'c_cs201',
        semesterId: 'sem_3',
        courseCode: 'CS201',
        title: 'Big-O Complexity Comparison',
        description: 'Quick reference for sorting and searching time/space complexities.',
        fileName: 'CS201_BigO_Guide.md',
        fileType: NoteFileType.md,
        fileSizeLabel: '32 KB',
        authorName: 'Dr. Usman Ali',
        uploadedAt: DateTime(2026, 11, 29),
        previewContent:
            '# Algorithm Complexity Cheat Sheet\n\n'
            '- Binary Search: O(log n)\n'
            '- Merge Sort: O(n log n) worst-case, O(n) space\n'
            '- Quick Sort: O(n log n) avg, O(n^2) worst-case\n'
            '- Hash Table Lookup: O(1) average',
      ),
      NoteModel(
        id: 'n_9',
        courseId: 'c_cs203',
        semesterId: 'sem_3',
        courseCode: 'CS203',
        title: 'x86 Registers & Addressing Modes',
        description: 'Overview of general-purpose registers, flags, and stack operations.',
        fileName: 'CS203_x86_Registers.pptx',
        fileType: NoteFileType.pptx,
        fileSizeLabel: '4.0 MB',
        authorName: 'Engr. Kamran Raza',
        uploadedAt: DateTime(2026, 11, 19),
        previewContent:
            '# x86 Architecture Basics\n\n'
            '- EAX: Accumulator\n'
            '- EBX: Base register\n'
            '- ECX: Loop counter\n'
            '- ESP / EBP: Stack pointer and base pointer',
      ),
      NoteModel(
        id: 'n_10',
        courseId: 'c_cs202',
        semesterId: 'sem_4',
        courseCode: 'CS202',
        title: 'PostgreSQL Normalization (1NF to BCNF)',
        description: 'Practical examples of decomposing tables to eliminate update anomalies.',
        fileName: 'CS202_Normalization_PostgreSQL.pdf',
        fileType: NoteFileType.pdf,
        fileSizeLabel: '1.9 MB',
        authorName: 'Prof. Hina Farooq',
        uploadedAt: DateTime(2026, 12, 1),
        previewContent:
            '# Database Normalization\n\n'
            '- 1NF: Atomic column values, no repeating groups.\n'
            '- 2NF: In 1NF and no partial dependencies on composite primary key.\n'
            '- 3NF: In 2NF and no transitive dependencies.\n'
            '- BCNF: Every determinant is a candidate key.',
      ),
      NoteModel(
        id: 'n_11',
        courseId: 'c_cs202',
        semesterId: 'sem_4',
        courseCode: 'CS202',
        title: 'SQL Joins & Indexing Workshop',
        description: 'INNER, LEFT, RIGHT joins plus B-Tree index performance tips in PostgreSQL.',
        fileName: 'CS202_SQL_Joins.md',
        fileType: NoteFileType.md,
        fileSizeLabel: '54 KB',
        authorName: 'Prof. Hina Farooq',
        uploadedAt: DateTime(2026, 12, 2),
        previewContent:
            '# PostgreSQL Joins & Indexes\n\n'
            'SELECT c.code, n.title\n'
            'FROM courses c\n'
            'INNER JOIN notes n ON n.course_id = c.id;\n\n'
            '- Use EXPLAIN ANALYZE to inspect sequential vs index scans.',
      ),
      NoteModel(
        id: 'n_12',
        courseId: 'c_cs204',
        semesterId: 'sem_4',
        courseCode: 'CS204',
        title: 'Process Scheduling & Deadlocks',
        description: 'FCFS, SJF, Round Robin scheduling and Banker\'s algorithm walkthrough.',
        fileName: 'CS204_Scheduling_Deadlocks.pdf',
        fileType: NoteFileType.pdf,
        fileSizeLabel: '2.3 MB',
        authorName: 'Dr. Salman Qureshi',
        uploadedAt: DateTime(2026, 11, 24),
        previewContent:
            '# Process Scheduling & Deadlocks\n\n'
            'Four Coffman conditions for Deadlock:\n'
            '1. Mutual Exclusion\n'
            '2. Hold and Wait\n'
            '3. No Preemption\n'
            '4. Circular Wait',
      ),
      NoteModel(
        id: 'n_13',
        courseId: 'c_se301',
        semesterId: 'sem_5',
        courseCode: 'SE301',
        title: 'Agile Scrum & Clean Architecture',
        description: 'Sprint ceremonies, user stories, and layered architecture patterns.',
        fileName: 'SE301_Agile_Architecture.pptx',
        fileType: NoteFileType.pptx,
        fileSizeLabel: '3.5 MB',
        authorName: 'Prof. Zainab Siddiqui',
        uploadedAt: DateTime(2026, 11, 27),
        previewContent:
            '# Agile & Clean Architecture\n\n'
            '- Keep business logic independent of frameworks and databases.\n'
            '- Use Repository interfaces so data sources remain swappable.',
      ),
      NoteModel(
        id: 'n_14',
        courseId: 'c_cs305',
        semesterId: 'sem_5',
        courseCode: 'CS305',
        title: 'TCP/IP & HTTP/3 Overview',
        description: 'Three-way handshake, congestion control, and modern transport protocols.',
        fileName: 'CS305_TCPIP_Notes.pdf',
        fileType: NoteFileType.pdf,
        fileSizeLabel: '1.7 MB',
        authorName: 'Engr. Fahad Noor',
        uploadedAt: DateTime(2026, 11, 21),
        previewContent:
            '# Computer Networks: TCP/IP\n\n'
            '- TCP 3-Way Handshake: SYN -> SYN-ACK -> ACK\n'
            '- UDP: Connectionless, low-latency, no guaranteed delivery.',
      ),
      NoteModel(
        id: 'n_15',
        courseId: 'c_cs302',
        semesterId: 'sem_6',
        courseCode: 'CS302',
        title: 'Flutter BLoC & Hive Persistence Guide',
        description: 'Complete guide to reactive state management with flutter_bloc and local caching with Hive.',
        fileName: 'CS302_Flutter_BLoC_Hive.pdf',
        fileType: NoteFileType.pdf,
        fileSizeLabel: '2.6 MB',
        authorName: 'Faiz (Student Contributor)',
        uploadedAt: DateTime(2026, 12, 3),
        previewContent:
            '# Flutter BLoC + Hive\n\n'
            '- Events flow into the BLoC, which emits immutable States.\n'
            '- Hive stores serialized maps locally for instant offline access.\n'
            '- Keep Repositories decoupled from UI widgets.',
      ),
      NoteModel(
        id: 'n_16',
        courseId: 'c_cs302',
        semesterId: 'sem_6',
        courseCode: 'CS302',
        title: 'Material 3 UI Design Checklist',
        description: 'Spacing, typography hierarchy, and accessible contrast guidelines.',
        fileName: 'CS302_Material3_Checklist.docx',
        fileType: NoteFileType.docx,
        fileSizeLabel: '510 KB',
        authorName: 'Prof. Mariam Javed',
        uploadedAt: DateTime(2026, 11, 30),
        previewContent:
            '# Material 3 Checklist\n\n'
            '- Use 8dp / 16dp consistent spacing grid.\n'
            '- Prefer NavigationBar for 3–5 top-level destinations.\n'
            '- Provide clear empty states with actionable buttons.',
      ),
      NoteModel(
        id: 'n_17',
        courseId: 'c_ai401',
        semesterId: 'sem_7',
        courseCode: 'AI401',
        title: 'Gradient Descent & Backpropagation',
        description: 'Mathematical intuition behind loss minimization and chain rule updates.',
        fileName: 'AI401_Backprop.pdf',
        fileType: NoteFileType.pdf,
        fileSizeLabel: '3.2 MB',
        authorName: 'Dr. Hamza Tariq',
        uploadedAt: DateTime(2026, 11, 29),
        previewContent:
            '# Gradient Descent & Backpropagation\n\n'
            '- Update rule: theta = theta - alpha * grad(Loss)\n'
            '- Learning rate alpha controls convergence speed vs stability.',
      ),
      NoteModel(
        id: 'n_18',
        courseId: 'c_cs499',
        semesterId: 'sem_8',
        courseCode: 'CS499',
        title: 'FYP Proposal & Thesis Template',
        description: 'Official formatting guidelines, abstract structure, and citation style.',
        fileName: 'CS499_FYP_Template.docx',
        fileType: NoteFileType.docx,
        fileSizeLabel: '950 KB',
        authorName: 'FYP Committee',
        uploadedAt: DateTime(2026, 11, 10),
        previewContent:
            '# Final Year Project Guidelines\n\n'
            '1. Problem Statement & Objectives\n'
            '2. Literature Review\n'
            '3. System Architecture & Methodology\n'
            '4. Implementation & Evaluation',
      ),
      NoteModel(
        id: 'n_pp_cs101',
        courseId: 'c_cs101',
        semesterId: 'sem_1',
        courseCode: 'CS101',
        title: 'CS101 Fall 2025 Final Exam Paper',
        description: 'Official Fall 2025 final exam covering number systems, Boolean algebra, and basic algorithms.',
        fileName: 'CS101_Final_Fall2025.pdf',
        fileType: NoteFileType.pdf,
        category: NoteCategory.pastPaper,
        fileSizeLabel: '1.1 MB',
        authorName: 'Exam Archive',
        uploadedAt: DateTime(2026, 11, 28),
        previewContent:
            '# CS101 Final Exam (Fall 2025)\n\n'
            'Q1 (15 pts): Convert (110101.101)2 to decimal and hexadecimal.\n'
            'Q2 (20 pts): Simplify F(A,B,C) = A\'BC + AB\'C + ABC using Boolean identities.\n'
            'Q3 (25 pts): Write pseudocode to find the second largest element in an array.',
      ),
      NoteModel(
        id: 'n_pp_cs201',
        courseId: 'c_cs201',
        semesterId: 'sem_3',
        courseCode: 'CS201',
        title: 'CS201 Spring 2025 Midterm Paper',
        description: 'Midterm past paper with questions on linked lists, stacks, queues, and asymptotic complexity.',
        fileName: 'CS201_Midterm_Spring2025.pdf',
        fileType: NoteFileType.pdf,
        category: NoteCategory.pastPaper,
        fileSizeLabel: '980 KB',
        authorName: 'Exam Archive',
        uploadedAt: DateTime(2026, 11, 26),
        previewContent:
            '# CS201 Midterm Exam (Spring 2025)\n\n'
            'Q1 (15 pts): Derive the tightest Big-O bound for T(n) = 2T(n/2) + n log n.\n'
            'Q2 (20 pts): Reverse a singly linked list in-place in O(n) time and O(1) space.\n'
            'Q3 (15 pts): Evaluate postfix expression: 5 3 2 * + 9 -.',
      ),
      NoteModel(
        id: 'n_pp_se301',
        courseId: 'c_se301',
        semesterId: 'sem_5',
        courseCode: 'SE301',
        title: 'SE301 Fall 2025 Final Paper + Solution',
        description: 'Past final exam on SDLC models, UML sequence diagrams, and black-box testing.',
        fileName: 'SE301_Final_Fall2025.pdf',
        fileType: NoteFileType.pdf,
        category: NoteCategory.pastPaper,
        fileSizeLabel: '1.6 MB',
        authorName: 'Exam Archive',
        uploadedAt: DateTime(2026, 11, 24),
        previewContent:
            '# SE301 Final Exam (Fall 2025)\n\n'
            'Q1 (20 pts): Compare Agile Scrum and Waterfall for safety-critical medical software.\n'
            'Q2 (25 pts): Design equivalence classes and boundary values for a course registration form.',
      ),
      NoteModel(
        id: 'n_pp_ai401',
        courseId: 'c_ai401',
        semesterId: 'sem_7',
        courseCode: 'AI401',
        title: 'AI401 Spring 2025 Final Exam Paper',
        description: 'Final exam covering gradient descent, SVM margins, bias-variance tradeoff, and k-means.',
        fileName: 'AI401_Final_Spring2025.pdf',
        fileType: NoteFileType.pdf,
        category: NoteCategory.pastPaper,
        fileSizeLabel: '1.3 MB',
        authorName: 'Exam Archive',
        uploadedAt: DateTime(2026, 11, 29),
        previewContent:
            '# AI401 Final Exam (Spring 2025)\n\n'
            'Q1 (20 pts): Explain L1 vs L2 regularization and their effect on feature sparsity.\n'
            'Q2 (25 pts): Compute one iteration of k-means (k=2) on the given 2D dataset.',
      ),
    ];

    final courseById = {for (final c in _courses) c.id: c};
    _notes = _notes.map((note) {
      final course = courseById[note.courseId];
      final inferredCategory =
          note.category == NoteCategory.note &&
              note.fileType == NoteFileType.pptx
          ? NoteCategory.slides
          : note.category;
      return note.copyWith(
        category: inferredCategory,
        department: note.department.isNotEmpty
            ? note.department
            : (course?.department ?? ''),
        subjectName: note.subjectName.isNotEmpty
            ? note.subjectName
            : (course?.name ?? ''),
      );
    }).toList();
  }

  @override
  Future<List<SemesterModel>> getSemesters() async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    return List.unmodifiable(_semesters);
  }

  @override
  Future<List<CourseModel>> getCoursesBySemester(String semesterId) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    return _courses.where((c) => c.semesterId == semesterId).toList();
  }

  @override
  Future<List<NoteModel>> getNotesByCourse(String courseId) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    return _notes.where((n) => n.courseId == courseId).toList();
  }

  @override
  Future<List<NoteModel>> getRecentNotes() async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final sorted = List<NoteModel>.from(_notes)
      ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));
    return sorted.take(8).toList();
  }

  @override
  Future<List<NoteModel>> searchNotes(String query) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    return _notes.where((note) {
      return note.title.toLowerCase().contains(q) ||
          note.subjectName.toLowerCase().contains(q) ||
          note.department.toLowerCase().contains(q) ||
          note.courseCode.toLowerCase().contains(q) ||
          note.description.toLowerCase().contains(q) ||
          note.authorName.toLowerCase().contains(q);
    }).toList();
  }
}
