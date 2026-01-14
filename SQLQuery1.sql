
-- =====================================
-- Database Creation with Filegroups
-- =====================================
 create DATABASE ExaminationSystem
ON 
PRIMARY (
    NAME = ExamSys_Primary,
    FILENAME = 'E:\ITI\SQL\SQL project\ExamSys_Primary.mdf',
    SIZE = 10MB,
    MAXSIZE = 100MB,
    FILEGROWTH = 5MB
),
FILEGROUP ExamData (
    NAME = ExamSys_ExamData,
    FILENAME = 'E:\ITI\SQL\SQL project\ExamSys_ExamData.ndf',
    SIZE = 20MB,
    MAXSIZE = 200MB,
    FILEGROWTH = 10MB
),
FILEGROUP StudentResults (
    NAME = ExamSys_StudentResults,
    FILENAME = 'E:\ITI\SQL\SQL project\ExamSys_StudentResults.ndf',
    SIZE = 20MB,
    MAXSIZE = 200MB,
    FILEGROWTH = 10MB
)
LOG ON (
    NAME = ExamSys_Log,
    FILENAME = 'E:\ITI\SQL\SQL project\ExamSys_Log.ldf',
    SIZE = 5MB,
    MAXSIZE = 50MB,
    FILEGROWTH = 5MB
);
GO


USE ExaminationSystem;
GO

-- =====================================

-- Core Structure Tables (Branch, Department, Track, Intake, Class)
-- =====================================

CREATE TABLE Branch (
    BranchID INT IDENTITY,
    BranchName NVARCHAR(100) NOT NULL,
	CONSTRAINT PK_Branch PRIMARY KEY(BranchID),
    CONSTRAINT UQ_Branch UNIQUE(BranchName)

);

CREATE TABLE Department (
    DeptID INT IDENTITY,
    DeptName NVARCHAR(100) NOT NULL,
    BranchID INT NOT NULL,
	CONSTRAINT PK_DeptID PRIMARY KEY(DeptID),
    CONSTRAINT UQ_Dept UNIQUE(DeptName, BranchID),
    CONSTRAINT FK_Department_Branch FOREIGN KEY (BranchID) REFERENCES Branch(BranchID)
);

CREATE TABLE Track (
    TrackID INT IDENTITY,
    TrackName NVARCHAR(100) NOT NULL,
    DeptID INT NOT NULL,
	CONSTRAINT PK_TrackID PRIMARY KEY(TrackID),
    CONSTRAINT UQ_Track UNIQUE(TrackName, DeptID),
    CONSTRAINT FK_Track_Department FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

CREATE TABLE Intake (
    IntakeID INT IDENTITY,
    IntakeName NVARCHAR(50) NOT NULL,
	CONSTRAINT PK_IntakeID PRIMARY KEY(IntakeID),
    CONSTRAINT UQ_IntakeName UNIQUE(IntakeName)
);

CREATE TABLE Class (
    ClassID INT IDENTITY,
    IntakeID INT NOT NULL,
    TrackID INT NOT NULL,
    BranchID INT NOT NULL,
	CONSTRAINT PK_ClassID PRIMARY KEY(ClassID),
    CONSTRAINT FK_Class_Intake FOREIGN KEY (IntakeID) REFERENCES Intake(IntakeID),
    CONSTRAINT FK_Class_Track FOREIGN KEY (TrackID) REFERENCES Track(TrackID),
    CONSTRAINT FK_Class_Branch FOREIGN KEY (BranchID) REFERENCES Branch(BranchID)
);

-- =====================================

-- Entities: Account, Student, Instructor, Course, TeachingAssignment
-- =====================================

CREATE TABLE Account (
    AccountID INT IDENTITY,
    Email NVARCHAR(100) NOT NULL,
    Password NVARCHAR(200) NOT NULL,
    Role NVARCHAR(50) NOT NULL CHECK (Role IN ('admin','manager','instructor','student')),
	CONSTRAINT PK_AccountID PRIMARY KEY(AccountID),
	CONSTRAINT UQ_Email UNIQUE(Email)
);

CREATE TABLE Student (
    StudentID INT IDENTITY,
    ClassID INT NOT NULL,
    AccountID INT NOT NULL,
    FullName NVARCHAR(100) NOT NULL,
	CONSTRAINT PK_StudentID PRIMARY KEY(StudentID),
	CONSTRAINT UQ_Student_AccountID UNIQUE(AccountID),
    CONSTRAINT FK_Student_Class FOREIGN KEY (ClassID) REFERENCES Class(ClassID),
    CONSTRAINT FK_Student_Account FOREIGN KEY (AccountID) REFERENCES Account(AccountID)
);

CREATE TABLE Instructor (
    InstructorID INT IDENTITY,
    AccountID INT NOT NULL,
    FullName NVARCHAR(100) NOT NULL,
    IsManager BIT DEFAULT 0,
	CONSTRAINT PK_InstructorID PRIMARY KEY(InstructorID),
	CONSTRAINT UQ_Instructor_AccountID UNIQUE(AccountID),
    CONSTRAINT FK_Instructor_Account FOREIGN KEY (AccountID) REFERENCES Account(AccountID)
);

CREATE TABLE Course (
    CourseID INT IDENTITY,
    Name NVARCHAR(100) NOT NULL,
    Description NVARCHAR(300),
    MaxDegree INT NOT NULL CHECK (MaxDegree > 0),
    MinDegree INT NOT NULL CHECK (MinDegree >= 0),
	CONSTRAINT PK_CourseID PRIMARY KEY(CourseID),
	CONSTRAINT UQ_Name UNIQUE(Name),
	CONSTRAINT CK_Course_MinMax CHECK (MinDegree < MaxDegree)

);

CREATE TABLE TeachingAssignment (
    AssignmentID INT IDENTITY,
    ClassID INT NOT NULL,
    CourseID INT NOT NULL,
    InstructorID INT NOT NULL,
    Year INT NOT NULL,
	CONSTRAINT PK_AssignmentID PRIMARY KEY(AssignmentID),
    CONSTRAINT FK_Assignment_Class FOREIGN KEY (ClassID) REFERENCES Class(ClassID),
    CONSTRAINT FK_Assignment_Course FOREIGN KEY (CourseID) REFERENCES Course(CourseID),
    CONSTRAINT FK_Assignment_Instructor FOREIGN KEY (InstructorID) REFERENCES Instructor(InstructorID),
    CONSTRAINT UQ_Assignment UNIQUE (ClassID, CourseID, InstructorID, Year)
);

-- =====================================

-- Question, Choice, Exam, ExamQuestion
-- =====================================

CREATE TABLE Question (
    QuestionID INT IDENTITY,
    CourseID INT NOT NULL,
    QuestionText NVARCHAR(MAX) NOT NULL,
    Type NVARCHAR(20) CHECK (Type IN ('mcq','truefalse','text')),
    CorrectAnswer NVARCHAR(300),
    ModelAnswer NVARCHAR(MAX),
	CONSTRAINT PK_QuestionID PRIMARY KEY(QuestionID),
    CONSTRAINT FK_Question_Course FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
) ON ExamData;

CREATE TABLE Choice (
    ChoiceID INT IDENTITY,
    QuestionID INT NOT NULL,
    ChoiceText NVARCHAR(300) NOT NULL,
    IsCorrect BIT,
	CONSTRAINT PK_ChoiceID PRIMARY KEY(ChoiceID),
    CONSTRAINT FK_Choice_Question FOREIGN KEY (QuestionID) REFERENCES Question(QuestionID)
) ON ExamData;

CREATE TABLE Exam (
    ExamID INT IDENTITY,
    InstructorID INT NOT NULL,
    CourseID INT NOT NULL,
    ClassID INT NOT NULL,
    StartTime DATETIME NOT NULL,
    EndTime DATETIME NOT NULL,
    ExamDate DATE NOT NULL,
    Year INT NOT NULL,
    Duration INT NOT NULL CHECK (Duration > 0),
    AllowanceOptions NVARCHAR(200),
    TotalDegree INT,
	CONSTRAINT PK_ExamID PRIMARY KEY(ExamID),
    CONSTRAINT FK_Exam_Instructor FOREIGN KEY (InstructorID) REFERENCES Instructor(InstructorID),
    CONSTRAINT FK_Exam_Course FOREIGN KEY (CourseID) REFERENCES Course(CourseID),
    CONSTRAINT FK_Exam_Class FOREIGN KEY (ClassID) REFERENCES Class(ClassID)
) ON ExamData;

CREATE TABLE ExamQuestion (
    ExamID INT NOT NULL,
    QuestionID INT NOT NULL,
    Degree INT NOT NULL,
    CONSTRAINT PK_ExamQuestion PRIMARY KEY (ExamID, QuestionID),
    CONSTRAINT FK_ExamQuestion_Exam FOREIGN KEY (ExamID) REFERENCES Exam(ExamID),
    CONSTRAINT FK_ExamQuestion_Question FOREIGN KEY (QuestionID) REFERENCES Question(QuestionID)
) ON ExamData;

-- =====================================
-- StudentExam, StudentAnswer, Indexes, Views, Functions, Triggers, Backup
-- =====================================

CREATE TABLE StudentExam (
    RefID INT IDENTITY,
    StudentID INT NOT NULL,
    ExamID INT NOT NULL,
    FinalResult DECIMAL(5,2),
    Status NVARCHAR(50) DEFAULT 'pending',
	CONSTRAINT PK_StudentExam_RefID PRIMARY KEY (RefID),
    CONSTRAINT FK_StudentExam_Student FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    CONSTRAINT FK_StudentExam_Exam FOREIGN KEY (ExamID) REFERENCES Exam(ExamID),
    CONSTRAINT UQ_StudentExam UNIQUE(StudentID, ExamID)
) ON StudentResults;

CREATE TABLE StudentAnswer (
    RefID INT IDENTITY,
    StudentExamID INT NOT NULL,
    QuestionID INT NOT NULL,
    ChoiceID INT NULL,
    AnswerText NVARCHAR(MAX),
    IsCorrect BIT,
    DegreeAwarded INT,
	CONSTRAINT PK_StudentAnswer_RefID PRIMARY KEY (RefID),
    CONSTRAINT FK_Answer_StudentExam FOREIGN KEY (StudentExamID) REFERENCES StudentExam(RefID),
    CONSTRAINT FK_Answer_Question FOREIGN KEY (QuestionID) REFERENCES Question(QuestionID),
    CONSTRAINT FK_Answer_Choice FOREIGN KEY (ChoiceID) REFERENCES Choice(ChoiceID)
) ON StudentResults;

---====================================
--INSERT data for all tables
--=====================================

-- Branch
INSERT INTO Branch (BranchName) VALUES ('Cairo Campus');
INSERT INTO Branch (BranchName) VALUES ('Alexandria Campus');

-- Department
INSERT INTO Department (DeptName, BranchID) VALUES ('Computer Science', 1);
INSERT INTO Department (DeptName, BranchID) VALUES ('Information Systems', 1);
INSERT INTO Department (DeptName, BranchID) VALUES ('AI Department', 2);

-- Track
INSERT INTO Track (TrackName, DeptID) VALUES ('Programming', 1);
INSERT INTO Track (TrackName, DeptID) VALUES ('Networks', 2);
INSERT INTO Track (TrackName, DeptID) VALUES ('Machine Learning', 3);

-- Intake
INSERT INTO Intake (IntakeName) VALUES ('2023');
INSERT INTO Intake (IntakeName) VALUES ('2024');

-- Class
INSERT INTO Class (IntakeID, TrackID, BranchID) VALUES (1, 1, 1);
INSERT INTO Class (IntakeID, TrackID, BranchID) VALUES (1, 2, 1);
INSERT INTO Class (IntakeID, TrackID, BranchID) VALUES (2, 3, 2);

-- Account
INSERT INTO Account (Email, Password, Role) VALUES ('admin@examsys.com', 'Admin@123', 'admin');
INSERT INTO Account (Email, Password, Role) VALUES ('manager@examsys.com', 'Manager@123', 'manager');
INSERT INTO Account (Email, Password, Role) VALUES ('instructor1@examsys.com', 'Inst@123', 'instructor');
INSERT INTO Account (Email, Password, Role) VALUES ('student1@examsys.com', 'Stud@123', 'student');

-- Instructor
INSERT INTO Instructor (AccountID, FullName, IsManager) VALUES (3, 'Dr. Ahmed Ali', 0);

-- Student
INSERT INTO Student (ClassID, AccountID, FullName) VALUES (1, 4, 'Mohamed Hassan');

-- Course
INSERT INTO Course (Name, Description, MaxDegree, MinDegree)
VALUES ('Databases', 'SQL Server basics and advanced topics', 100, 0);
INSERT INTO Course (Name, Description, MaxDegree, MinDegree)
VALUES ('Operating Systems', 'OS theory and practice', 100, 0);

-- TeachingAssignment
INSERT INTO TeachingAssignment (ClassID, CourseID, InstructorID, Year) VALUES (1, 1, 1, 2023);
INSERT INTO TeachingAssignment (ClassID, CourseID, InstructorID, Year) VALUES (2, 2, 1, 2023);

-- Question
INSERT INTO Question (CourseID, QuestionText, Type, CorrectAnswer, ModelAnswer)
VALUES (1, 'What does SQL stand for?', 'text', 'Structured Query Language', 'Structured Query Language');
INSERT INTO Question (CourseID, QuestionText, Type, CorrectAnswer, ModelAnswer)
VALUES (1, 'Which of these is a primary key?', 'mcq', 'StudentID', 'StudentID');
INSERT INTO Question (CourseID, QuestionText, Type, CorrectAnswer, ModelAnswer)
VALUES (2, 'Is an operating system required to manage processes?', 'truefalse', 'true', 'Yes');

-- Choice
INSERT INTO Choice (QuestionID, ChoiceText, IsCorrect) VALUES (2, 'StudentID', 1);
INSERT INTO Choice (QuestionID, ChoiceText, IsCorrect) VALUES (2, 'Email', 0);
INSERT INTO Choice (QuestionID, ChoiceText, IsCorrect) VALUES (2, 'Password', 0);
INSERT INTO Choice (QuestionID, ChoiceText, IsCorrect) VALUES (3, 'True', 1);

-- Exam
INSERT INTO Exam (InstructorID, CourseID, ClassID, StartTime, EndTime, ExamDate, Year, Duration, AllowanceOptions, TotalDegree)
VALUES (1, 1, 1, '2023-06-01 10:00', '2023-06-01 12:00', '2023-06-01', 2023, 120, 'Open book', 100);

INSERT INTO Exam (InstructorID, CourseID, ClassID, StartTime, EndTime, ExamDate, Year, Duration, AllowanceOptions, TotalDegree)
VALUES (1, 2, 2, '2023-07-10 09:00', '2023-07-10 11:00', '2023-07-10', 2023, 120, 'Closed book', 100);

-- ExamQuestion
INSERT INTO ExamQuestion (ExamID, QuestionID, Degree) VALUES (1, 1, 20);
INSERT INTO ExamQuestion (ExamID, QuestionID, Degree) VALUES (1, 2, 80);
INSERT INTO ExamQuestion (ExamID, QuestionID, Degree) VALUES (2, 3, 100);

-- StudentExam
INSERT INTO StudentExam (StudentID, ExamID, FinalResult, Status) VALUES (1, 1, NULL, 'pending');

-- StudentAnswer
INSERT INTO StudentAnswer (StudentExamID, QuestionID, ChoiceID, AnswerText, IsCorrect, DegreeAwarded)
VALUES (1, 1, NULL, 'Structured Query Language', 1, 20);

INSERT INTO StudentAnswer (StudentExamID, QuestionID, ChoiceID, AnswerText, IsCorrect, DegreeAwarded)
VALUES (1, 2, 1, NULL, 1, 80);





-- Indexes
CREATE INDEX IX_Account_Email ON Account(Email);
CREATE INDEX IX_Course_Name ON Course(Name);
CREATE INDEX IX_Exam_Date ON Exam(ExamDate);
CREATE INDEX IX_Student_Class ON Student(ClassID);
CREATE INDEX IX_Question_Type ON Question(Type);

-- Views
GO;
CREATE VIEW View_StudentResults AS
SELECT s.FullName, c.Name AS CourseName, se.FinalResult, se.Status
FROM StudentExam se
JOIN Student s ON se.StudentID = s.StudentID
JOIN Exam e ON se.ExamID = e.ExamID
JOIN Course c ON e.CourseID = c.CourseID;

GO;
CREATE VIEW View_InstructorQuestions AS
SELECT q.QuestionText, q.Type, c.Name AS CourseName
FROM Question q
JOIN Course c ON q.CourseID = c.CourseID;

-- Function
GO;
CREATE FUNCTION CalculateStudentResult(@StudentExamID INT)
RETURNS DECIMAL(5,2)
AS
BEGIN
    DECLARE @Result DECIMAL(5,2);
    SELECT @Result = SUM(DegreeAwarded)
    FROM StudentAnswer
    WHERE StudentExamID = @StudentExamID;
    RETURN ISNULL(@Result,0);
END;

-- Trigger
GO
CREATE TRIGGER Trg_CheckExamDegree
ON ExamQuestion
AFTER INSERT, UPDATE
AS
BEGIN
    DECLARE @ExamID INT;
    SELECT TOP 1 @ExamID = ExamID FROM inserted;

    DECLARE @CourseID INT;
    SELECT @CourseID = CourseID FROM Exam WHERE ExamID = @ExamID;

    DECLARE @MaxDegree INT;
    SELECT @MaxDegree = MaxDegree FROM Course WHERE CourseID = @CourseID;

    DECLARE @Total INT;
    SELECT @Total = SUM(Degree) FROM ExamQuestion WHERE ExamID = @ExamID;

    IF (@Total > @MaxDegree)
        THROW 50004, 'Total exam degree exceeds course maximum!', 1;
END;


-- =====================================
-- Trigger to prevent duplicate role usage
-- =====================================
GO
CREATE TRIGGER Trg_Account_SingleRole
ON Student
AFTER INSERT
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM Inserted i
        JOIN Instructor ins ON i.AccountID = ins.AccountID
    )
    BEGIN
        ROLLBACK;
        THROW 50005, 'This account is already assigned as an Instructor. Cannot assign as Student too.', 1;
    END
END;
GO

CREATE TRIGGER Trg_Account_SingleRole_Instructor
ON Instructor
AFTER INSERT
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM Inserted i
        JOIN Student s ON i.AccountID = s.AccountID
    )
    BEGIN
        ROLLBACK;
        THROW 50006, 'This account is already assigned as a Student. Cannot assign as Instructor too.', 1;
    END
END;
GO


-- =====================================
-- Procedure to create an Exam with Questions (manual or random)
-- =====================================
GO
CREATE PROCEDURE CreateExam
    @InstructorID INT,
    @CourseID INT,
    @ClassID INT,
    @StartTime DATETIME,
    @EndTime DATETIME,
    @ExamDate DATE,
    @Year INT,
    @Duration INT,
    @AllowanceOptions NVARCHAR(200) = NULL,
    @Mode NVARCHAR(10),              -- 'manual' or 'random'
    @QuestionIDs NVARCHAR(MAX) = NULL, -- manual mode: comma-separated IDs
    @NumQuestions INT = NULL           -- random mode
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @ExamID INT, @MaxDegree INT, @TotalDegree INT;

    -- 1. Get MaxDegree of Course
    SELECT @MaxDegree = MaxDegree FROM Course WHERE CourseID = @CourseID;

    -- 2. Create exam (TotalDegree initially = 0)
    INSERT INTO Exam (InstructorID, CourseID, ClassID, StartTime, EndTime, ExamDate, Year, Duration, AllowanceOptions, TotalDegree)
    VALUES (@InstructorID, @CourseID, @ClassID, @StartTime, @EndTime, @ExamDate, @Year, @Duration, @AllowanceOptions, 0);

    SET @ExamID = SCOPE_IDENTITY();

    -- 3. Add questions manually
    IF (@Mode = 'manual' AND @QuestionIDs IS NOT NULL)
    BEGIN
        INSERT INTO ExamQuestion (ExamID, QuestionID, Degree)
        SELECT @ExamID, value, 1
        FROM STRING_SPLIT(@QuestionIDs, ',');
    END

    -- 4. Add questions randomly
    ELSE IF (@Mode = 'random' AND @NumQuestions IS NOT NULL)
    BEGIN
        INSERT INTO ExamQuestion (ExamID, QuestionID, Degree)
        SELECT TOP (@NumQuestions) @ExamID, q.QuestionID, 1
        FROM Question q
        WHERE q.CourseID = @CourseID
        ORDER BY NEWID();
    END

    -- 5. Calculate total degree
    SELECT @TotalDegree = SUM(Degree) 
    FROM ExamQuestion 
    WHERE ExamID = @ExamID;

    -- 6. Check against course MaxDegree
    IF (@TotalDegree > @MaxDegree)
    BEGIN
        -- rollback if exceeds
        ROLLBACK TRANSACTION;
        THROW 50007, 'Total exam degree exceeds course maximum degree!', 1;
        RETURN;
    END

    -- 7. Update Exam TotalDegree
    UPDATE Exam
    SET TotalDegree = @TotalDegree
    WHERE ExamID = @ExamID;

    -- 8. Return created ExamID
    SELECT @ExamID AS CreatedExamID, @TotalDegree AS TotalDegree;
END;
GO






-- Backup
BACKUP DATABASE ExaminationSystem
TO DISK = 'D:\ITI_Minya\009 SQL\Project\DB\ExaminationSystem_FULL.bak'
WITH FORMAT, INIT, NAME = 'ExaminationSystem-Full Backup', STATS = 10;
GO

-- =====================================
-- DB Roles & Permission model
-- =====================================
CREATE ROLE db_admin;     
CREATE ROLE db_manager;   
CREATE ROLE db_instructor; 
CREATE ROLE db_student;  


CREATE LOGIN exam_admin WITH PASSWORD = '123';
CREATE LOGIN exam_manager WITH PASSWORD = '123';
CREATE LOGIN exam_instructor WITH PASSWORD = '123';
CREATE LOGIN exam_student WITH PASSWORD = '123';

CREATE USER exam_admin_user FOR LOGIN exam_admin;
CREATE USER exam_manager_user FOR LOGIN exam_manager;
CREATE USER exam_instructor_user FOR LOGIN exam_instructor;
CREATE USER exam_student_user FOR LOGIN exam_student;

-- Admin: grant rights
GRANT ALTER, CONTROL, VIEW DEFINITION TO db_admin;

-- Manager rights: manage Branch, Department, Track, Intake, Class, Course, Instructor, Student
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.Branch TO db_manager;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.Department TO db_manager;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.Track TO db_manager;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.Intake TO db_manager;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.Class TO db_manager;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.Course TO db_manager;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.Instructor TO db_manager;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.Student TO db_manager;

-- Instructor rights: manage Question, Choice, create Exam, view related data
GRANT SELECT ON dbo.Course TO db_instructor;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.Question TO db_instructor;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.Choice TO db_instructor;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.Exam TO db_instructor;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.ExamQuestion TO db_instructor;

-- Students: can see their exams & insert answers
GRANT SELECT ON dbo.Exam TO db_student;
GRANT SELECT, INSERT, UPDATE ON dbo.StudentExam TO db_student;  -- students can create their exam record or it may be created by instructor
GRANT SELECT, INSERT, UPDATE ON dbo.StudentAnswer TO db_student;


--insert into Account values('test@admin.com', '123','admin');
--insert into Instructor values (1,'test Admin',1)
--insert into Class values(1,1,1)
--insert into Department values('test',1)
--insert into Track values('Dot Net',1)
--insert into Intake values('test')
--insert into Branch values('test')

--insert into Student values(2,1,'test student')






