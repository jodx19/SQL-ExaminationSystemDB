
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


-- functions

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


-- views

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


-- triggers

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
