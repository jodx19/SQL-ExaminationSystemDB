create database examinationsystem;
go

use examinationsystem;
go

-- ================================
-- branch table
-- ================================
create table branch (
    branchid int identity primary key,
    branchname nvarchar(100) not null
);

-- ================================
-- department table
-- ================================
create table department (
    deptid int identity primary key,
    deptname nvarchar(100) not null,
    branchid int not null foreign key references branch(branchid)
);

-- ================================
-- track table
-- ================================
create table track (
    trackid int identity primary key,
    trackname nvarchar(100) not null,
    deptid int not null foreign key references department(deptid)
);

-- ================================
-- intake table
-- ================================
create table intake (
    intakeid int identity primary key,
    name nvarchar(50) not null
);

-- ================================
-- class table
-- ================================
create table class (
    classid int identity primary key,
    intakeid int not null foreign key references intake(intakeid),
    trackid int not null foreign key references track(trackid),
    branchid int not null foreign key references branch(branchid)
);

-- ================================
-- account table
-- ================================
create table account (
    accountid int identity primary key,
    email nvarchar(100) unique not null,
    password nvarchar(100) not null,
    role nvarchar(50) not null
);

-- ================================
-- student table
-- ================================
create table student (
    studentid int identity primary key,
    classid int not null foreign key references class(classid),
    accountid int not null foreign key references account(accountid),
    fullname nvarchar(100) not null
);

-- ================================
-- instructor table
-- ================================
create table instructor (
    instructorid int identity primary key,
    accountid int not null foreign key references account(accountid),
    fullname nvarchar(100) not null,
    ismanager bit default 0
);

-- ================================
-- course table
-- ================================
create table course (
    courseid int identity primary key,
    name nvarchar(100) not null,
    description nvarchar(300),
    maxdegree int not null,
    mindegree int not null
);

-- ================================
-- teachingassignment table
-- ================================
create table teachingassignment (
    assignmentid int identity primary key,
    classid int not null foreign key references class(classid),
    courseid int not null foreign key references course(courseid),
    instructorid int not null foreign key references instructor(instructorid),
    year int not null
);

-- ================================
-- question table
-- ================================
create table question (
    questionid int identity primary key,
    courseid int not null foreign key references course(courseid),
    questiontext nvarchar(max) not null,
    type nvarchar(20) check (type in ('mcq','truefalse','text')),
    correctanswer nvarchar(300),
    modelanswer nvarchar(max)
);

-- ================================
-- choice table
-- ================================
create table choice (
    choiceid int identity primary key,
    questionid int not null foreign key references question(questionid),
    choicetext nvarchar(300) not null,
    iscorrect bit
);

-- ================================
-- exam table
-- ================================
create table exam (
    examid int identity primary key,
    instructorid int not null foreign key references instructor(instructorid),
    courseid int not null foreign key references course(courseid),
    classid int not null foreign key references class(classid),
    starttime datetime not null,
    endtime datetime not null,
    date date not null,
    year int not null,
    duration int not null,
    allowanceoptions nvarchar(200),
    totaldegree int
);

-- ================================
-- examquestion table
-- ================================
create table examquestion (
    examid int not null foreign key references exam(examid),
    questionid int not null foreign key references question(questionid),
    degree int not null,
    primary key (examid, questionid)
);

-- ================================
-- studentexam table
-- ================================
create table studentexam (
    relid int identity primary key,
    studentid int not null foreign key references student(studentid),
    examid int not null foreign key references exam(examid),
    finalresult decimal(5,2),
    status nvarchar(50)
);

-- ================================
-- studentanswer table
-- ================================
create table studentanswer (
    relid int identity primary key,
    studentexamid int not null foreign key references studentexam(relid),
    questionid int not null foreign key references question(questionid),
    choiceid int null foreign key references choice(choiceid),
    answertext nvarchar(max),
    iscorrect bit,
    degreeawarded int
);








--insert test data + create procedures, functions, views, triggers

use examinationsystem;
go

-- ================================
-- insert test data
-- ================================
insert into branch (branchname) values ('cairo'), ('alexandria');

insert into department (deptname, branchid) values ('computer science', 1), ('information systems', 1), ('ai department', 2);

insert into track (trackname, deptid) values ('programming', 1), ('networks', 2), ('machine learning', 3);

insert into intake (name) values ('2023'), ('2024');

insert into class (intakeid, trackid, branchid) values (1,1,1), (1,2,1), (2,3,2);

insert into account (email, password, role) values
('admin@sys.com','admin123','admin'),
('manager@sys.com','manager123','manager'),
('instructor1@sys.com','inst123','instructor'),
('student1@sys.com','stud123','student');

insert into instructor (accountid, fullname, ismanager) values (3,'dr. ahmed ali',0);

insert into student (classid, accountid, fullname) values (1,4,'mohamed hassan');

insert into course (name, description, maxdegree, mindegree) values ('databases','sql server course',100,50);

insert into teachingassignment (classid, courseid, instructorid, year) values (1,1,1,2023);

insert into question (courseid, questiontext, type, correctanswer, modelanswer)
values
(1,'sql stands for?','text','structured query language','structured query language'),
(1,'which of these is a primary key?','mcq','studentid','studentid');

insert into choice (questionid, choicetext, iscorrect)
values
(2,'studentid',1),
(2,'email',0),
(2,'password',0);

insert into exam (instructorid, courseid, classid, starttime, endtime, date, year, duration, allowanceoptions, totaldegree)
values (1,1,1,'2023-06-01 10:00','2023-06-01 12:00','2023-06-01',2023,120,'open book',100);

insert into examquestion (examid, questionid, degree) values (1,1,20),(1,2,80);

insert into studentexam (studentid, examid, finalresult, status) values (1,1,null,'pending');

-- ================================
-- stored procedures
-- ================================
-- add student
create procedure addstudent @classid int, @accountid int, @fullname nvarchar(100)
as
begin
    insert into student (classid, accountid, fullname)
    values (@classid, @accountid, @fullname);
end
go

-- add question
create procedure addquestion @courseid int, @questiontext nvarchar(max), @type nvarchar(20), @correctanswer nvarchar(300), @modelanswer nvarchar(max)
as
begin
    insert into question (courseid, questiontext, type, correctanswer, modelanswer)
    values (@courseid, @questiontext, @type, @correctanswer, @modelanswer);
end
go

-- ================================
-- functions
-- ================================
-- calculate student result
create function calculatestudentresult(@studentexamid int)
returns decimal(5,2)
as
begin
    declare @result decimal(5,2);
    select @result = sum(degreeawarded)
    from studentanswer
    where studentexamid = @studentexamid;
    return isnull(@result,0);
end
go

-- ================================
-- views
-- ================================
-- view student results
create view view_studentresults as
select s.fullname, c.name as coursename, se.finalresult, se.status
from studentexam se
join student s on se.studentid = s.studentid
join exam e on se.examid = e.examid
join course c on e.courseid = c.courseid;
go

-- view instructor questions
create view view_instructorquestions as
select q.questiontext, q.type, c.name as coursename
from question q
join course c on q.courseid = c.courseid;

-- ================================
-- triggers
-- ================================
-- prevent inserting examquestions with total degree > course maxdegree
create trigger trg_checkexamdegree
on examquestion
after insert, update
as
begin
    declare @examid int;
    select top 1 @examid = examid from inserted;

    declare @courseid int;
    select @courseid = courseid from exam where examid = @examid;

    declare @maxdegree int;
    select @maxdegree = maxdegree from course where courseid = @courseid;

    declare @total int;
    select @total = sum(degree) from examquestion where examid = @examid;

    if (@total > @maxdegree)
    begin
        raiserror('total exam degree exceeds course maximum degree!',16,1);
        rollback;
    end
end;
go
