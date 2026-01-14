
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


-- stored procedures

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

