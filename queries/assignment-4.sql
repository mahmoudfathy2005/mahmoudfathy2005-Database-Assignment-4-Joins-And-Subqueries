USE LmsTrainingLab
GO

-- Task 01
SELECT 
	c.Code AS Code,
    UPPER(c.Title) AS Course,
    d.Name AS Department,
    CONCAT(CAST(c.CreditHours AS INT), ' credit hours') AS CreditHours,
    CONCAT(CAST(c.Price AS DECIMAL(10, 2)), ' EGP') AS Price
FROM academic.Courses C
INNER JOIN academic.Departments D
	ON D.Id = C.DepartmentId
WHERE C.IsActive = 1
ORDER BY C.Price DESC ,C.Code ASC


-- Task 02
SELECT D.Code as DeptCode , d.Name as Department , c.Code as CourseCode , ISNULL(c.Title  ,'No Courses Available') as Course
FROM academic.Departments D
	LEFT JOIN academic.Courses C
		ON D.Id = C.DepartmentId
ORDER BY d.Name ASC, c.Title ASC



-- Task 03 
SELECT S.StudentNumber AS StudentNo , 
	   CONCAT(u.FirstName, N' ', u.LastName) as  FullName ,
	   u.Email as Email , 
	   ISNULL(U.PhoneNumber ,N'Not Provided') as Phone,
	   s.AdmissionDate as Admitted ,
	   DATEDIFF(DAY ,S.AdmissionDate ,SYSUTCDATETIME()) AS DaysSinceAdmission ,
	   s.CurrentGpa as GPA
FROM [identity].Users U 
INNER JOIN [identity].StudentProfiles S
	ON U.Id = S.UserId
order by s.AdmissionDate desc ,s.StudentNumber asc



-- Task 04

SELECT Code AS Code ,C.Title as Course , CAST (CreditHours AS INT ) as CreditHours ,CAST (Price AS decimal(10,2)) as Price
FROM academic.Courses C
LEFT JOIN content.CourseModules M
	ON C.Id = M.CourseId
WHERE C.IsActive = 1 AND M.Id IS NULL
order by C.CreditHours desc , C.Title asc 



-- Task 05 

SELECT SP.StudentNumber AS StudentNo ,
	   I.InvoiceNumber AS Invoice  ,
	   I.TotalAmount AS Total , 
	   i.PaidAmount as Paid ,
	   i.TotalAmount - I.PaidAmount AS Remaining ,
	   I.DueAtUtc AS DueUtc ,
	   DATEDIFF(DAY ,SYSUTCDATETIME(),DueAtUtc ) AS DaysUntilDue 
FROM [identity].StudentProfiles SP 
INNER JOIN finance.Invoices I
	ON SP.Id = I.StudentId
WHERE I.PaidAmount < I.TotalAmount
ORDER BY Remaining DESC , Invoice ASC


-- Task 06
SELECT i.InvoiceNumber AS Invoice,
    CAST(i.TotalAmount AS DECIMAL(10, 2)) AS InvoiceTotal,
    CAST(ISNULL(p.Amount, 0) AS DECIMAL(10, 2)) AS Payment,
    p.PaidAtUtc AS PaidAtUtc,
    CASE 
        WHEN p.Id IS NOT NULL THEN N'Payment Recorded'
        ELSE N'No Qualifying Payment'
    END AS Status
FROM finance.Invoices I
LEFT JOIN finance.Payments P
	 ON I.Id = P.InvoiceId AND P.Amount >= 500
ORDER BY 
    i.InvoiceNumber ASC,
    p.PaidAtUtc DESC;
	

-- Task 07
SELECT 
	c.Title AS Course,
    CONCAT(c.Code, N'-', s.SectionCode) AS Section,
    t.Name AS Term,
    s.Capacity AS Seats,
    DATEDIFF(DAY, t.StartDate, t.EndDate) AS TermLengthDays
FROM delivery.Sections S
INNER JOIN academic.Courses C
		ON C.Id = S.CourseId 
INNER JOIN  delivery.AcademicTerms T
		ON T.Id = S.TermId
WHERE C.IsActive = 1
ORDER BY T.StartDate DESC , Section ASC



-- Task 08

SELECT SP.StudentNumber AS StudentNo,
	   CONCAT(U.FirstName,' ',U.LastName)AS FullName,
	   S.SectionCode as Section ,
	   E.EnrolledAtUtc as EnrolledAtUtc,
	   E.FinalScore AS FinalScore,
	   ISNULL(E.FinalGrade, N'Pending') AS Grade
FROM [identity].StudentProfiles SP
INNER JOIN [identity].Users  U
	ON U.ID = SP.UserId
INNER JOIN delivery.Enrollments E 
	ON  E.StudentId = SP.Id
INNER JOIN delivery.Sections S
	ON S.ID = E.SectionId
ORDER BY E.FinalScore DESC , SP.StudentNumber ASC 


-- Task 09

SELECT 
	c.Title AS Course,
    m.Title AS Module,
    l.Title AS Lesson,
    ISNULL(l.EstimatedMinutes, 0) AS Minutes,
    CASE 
        WHEN m.Id IS NULL THEN N'Module Missing'
        WHEN l.Id IS NULL THEN N'Lesson Missing'
        WHEN l.IsPublished = 1 THEN N'Ready'
        ELSE N'Draft'
    END AS Status
FROM academic.Courses C 
LEFT JOIN content.CourseModules M
	ON C.ID = M.CourseId
LEFT JOIN content.Lessons L
	ON M.Id = L.ModuleId
ORDER BY C.Title ASC , M.SortOrder ASC ,L.SortOrder ASC



-- Task 10
SELECT IP.EmployeeNumber AS EmployeeNo,
	   CONCAT( U.FirstName,' ',U.LastName) AS Instructor ,
	   IP.AcademicTitle as Title ,
	   C.Title AS Course ,
	   S.SectionCode as Section,
	   DATEDIFF(MONTH,IP.HireDate,SYSUTCDATETIME()) AS  MonthsOfService,
	   CASE 
			WHEN SI.IsPrimary = 1 THEN N'Lead Instructor'
			ELSE N'Supporting Instructor'
	   END AS  Responsibility
FROM [identity].InstructorProfiles IP
INNER JOIN [identity].Users U
	ON U.ID = IP.UserId
INNER JOIN delivery.SectionInstructors SI
	ON IP.Id = SI.InstructorId
INNER JOIN delivery.Sections S
	ON S.Id = SI.SectionId
INNER JOIN academic.Courses C
	ON C.ID = S.CourseId 
ORDER BY IP.HireDate ASC , Instructor ASC



-- Task 11
SELECT 
    sp.StudentNumber AS StudentNo,
    CONCAT(u.FirstName, N' ', u.LastName) AS Name,
    c.Code AS Code,
    c.Title AS Course,
    s.SectionCode AS Section,
    c.PassingScore AS PassMark,
    e.FinalScore AS Score,
    e.FinalScore - c.PassingScore AS Difference,
    CASE 
        WHEN e.FinalScore IS NULL THEN N'Pending'
        WHEN e.FinalScore >= c.PassingScore THEN N'Passed'
        ELSE N'Failed'
    END AS Result
FROM delivery.Enrollments AS e
INNER JOIN [identity].StudentProfiles AS sp
    ON sp.Id = e.StudentId
INNER JOIN [identity].Users AS u
    ON u.Id = sp.UserId
INNER JOIN delivery.Sections AS s
    ON s.Id = e.SectionId
INNER JOIN academic.Courses AS c
    ON c.Id = s.CourseId
ORDER BY 
    c.Title ASC,
    e.FinalScore DESC;


-- Task 12
SELECT C.Title as Course ,
	   S.SectionCode as Section,
	   s.Capacity as Capacity,
	   COUNT(*) as SeatsTaken ,
	   s.Capacity - COUNT(*) SeatsLeft,
	   CAST(COUNT(e.Id) * 100.0 / NULLIF(s.Capacity, 0) AS DECIMAL(10, 2)) AS OccupancyPct
FROM delivery.Enrollments E
INNER JOIN delivery.Sections S
	ON S.Id =E.SectionId
INNER JOIN academic.Courses C
	ON C.Id = S.CourseId
INNER JOIN ref.EnrollmentStatuses ES
	ON E.EnrollmentStatusId = ES.Id
WHERE C.IsActive = 1  AND ES.CountsTowardCapacity =1
GROUP BY s.Id, S.SectionCode ,c.Title ,s.Capacity
HAVING COUNT(*) >= 20
ORDER BY OccupancyPct DESC , S.SectionCode ASC



-- Task 13
SELECT C.Code AS Code,
	   C.Title as Course ,
	   COUNT(e.Id) AS Graded ,
	   CAST(MAX(e.FinalScore) AS DECIMAL(10, 2)) AS Highest,
       CAST(MIN(e.FinalScore) AS DECIMAL(10, 2)) AS Lowest,
       CAST(AVG(e.FinalScore) AS DECIMAL(10, 2)) AS Average,
	   SUM(CASE WHEN E.FinalScore >= C.PassingScore THEN 1 ELSE 0 END ) AS Passed,
	   SUM(CASE WHEN E.FinalScore < C.PassingScore THEN 1 ELSE 0 END ) AS Failed
FROM delivery.Sections S
INNER JOIN academic.Courses C
	ON C.ID = S.CourseId
INNER JOIN delivery.Enrollments E
	ON S.Id = E.SectionId
WHERE C.IsActive =1 AND  e.FinalScore IS NOT NULL
GROUP BY C.Id ,C.Code ,C.Title,C.PassingScore 
HAVING COUNT(E.ID) >= 10 AND AVG(E.FinalScore)>=85
ORDER BY Average DESC , C.Code ASC




-- Task 14
SELECT DATEPART(YEAR,E.EnrolledAtUtc) AS Year,
	   DATEPART(MONTH,E.EnrolledAtUtc) AS MonthNo,
	   DATENAME(MONTH,E.EnrolledAtUtc) AS Month,
	   COUNT(E.Id) as Enrollments,
	   COUNT(DISTINCT E.StudentId) AS Students,
	   COUNT(DISTINCT S.CourseId) AS Courses
FROM [delivery].[Enrollments] E
INNER JOIN delivery.Sections S
	ON S.Id = E.SectionId
where E.EnrolledAtUtc >= DATEFROMPARTS(YEAR(GETUTCDATE()),1,1) AND 
	   E.EnrolledAtUtc < DATEFROMPARTS(YEAR(GETUTCDATE())+ 1 , 1 , 1)
GROUP BY  DATEPART(YEAR,E.EnrolledAtUtc), DATEPART(MONTH,E.EnrolledAtUtc),DATENAME(MONTH,E.EnrolledAtUtc)
HAVING COUNT(E.Id) >= 20
ORDER BY Year asc ,MonthNo asc 




-- Task 15

SELECT C1.Code AS Code , C1.Title AS Title  , C1.Price AS Price 
FROM academic.Courses C1
WHERE C1.Price > ( SELECT AVG(Price )
				  FROM academic.Courses
				  where IsActive =1 )
	  and c1.IsActive = 1			  
ORDER BY C1.Price DESC  , C1.Code ASC



-- Task 16
SELECT C1.Code AS Code,
	   C1.Title as Course,
	   c1.CreditHours as CreditHours,
	   c1.Price as Price 
FROM academic.Courses C1
WHERE C1.CreditHours IN ( SELECT DISTINCT TOP(2)  C2.CreditHours
							FROM academic.Courses C2 
							WHERE C2.IsActive =1 
							ORDER BY C2.CreditHours DESC)
	  AND C1.IsActive = 1

ORDER BY C1.CreditHours DESC , C1.Price DESC , C1.Code ASC 


	
-- Task 17
SELECT 
    c.Code AS Code,
    c.Title AS Course,
    c.CreditHours AS CreditHours,
    c.Price AS Price
FROM academic.Courses AS c
WHERE c.IsActive = 1
  AND c.Price = (
      SELECT MAX(c2.Price)
      FROM academic.Courses AS c2
      WHERE c2.IsActive = 1
        AND c2.Price < (
            SELECT MAX(c3.Price)
            FROM academic.Courses AS c3
            WHERE c3.IsActive = 1
        )
  )
ORDER BY 
    c.CreditHours DESC,
    c.Title ASC,
    c.Code ASC;



	-- Task 18
select  D.Name AS Department, 
	   C1.Code as Code  ,
	   C1.Title as Course ,
	   C1.Price as Price
from academic.Courses c1 
INNER JOIN academic.Departments D
	ON C1.DepartmentId = D.Id
where c1.IsActive  =1  AND C1.Price = ( SELECT MAX( C2.Price )
										FROM academic.Courses C2 
										WHERE C2.IsActive =1 AND C2.DepartmentId = C1.DepartmentId)
ORDER BY D.Name ASC ,C1.Title ASC , C1.Code ASC




-- Task 19
SELECT 
    d.Name AS Department,
    COUNT(ca.CourseId) AS GradedCourses,
    CAST(AVG(ca.CourseAvg) AS DECIMAL(10, 2)) AS DepartmentAverage
FROM academic.Departments AS d
INNER JOIN (
    SELECT 
        c.Id AS CourseId,
        c.DepartmentId AS DepartmentId,
        AVG(e.FinalScore) AS CourseAvg
    FROM academic.Courses AS c
    INNER JOIN delivery.Sections AS s
        ON s.CourseId = c.Id
    INNER JOIN delivery.Enrollments AS e
        ON e.SectionId = s.Id
    WHERE e.FinalScore IS NOT NULL
    GROUP BY 
        c.Id,
        c.DepartmentId
) AS ca
    ON ca.DepartmentId = d.Id
GROUP BY 
    d.Id,
    d.Name
ORDER BY 
    DepartmentAverage DESC,
    d.Name ASC;







-- Task 20


-- 20.1
-- Rows returned by A but not B
SELECT DISTINCT s.Id, s.StudentNumber
FROM [identity].StudentProfiles AS s
INNER JOIN delivery.Enrollments AS e
    ON e.StudentId = s.Id

EXCEPT

SELECT s.Id, s.StudentNumber
FROM [identity].StudentProfiles AS s
WHERE EXISTS
(
    SELECT 1
    FROM delivery.Enrollments AS e
    WHERE e.StudentId = s.Id
)

--A
SET STATISTICS IO ON
SET STATISTICS TIME ON

SELECT DISTINCT s.Id, s.StudentNumber
FROM [identity].StudentProfiles AS s
INNER JOIN delivery.Enrollments AS e
    ON e.StudentId = s.Id

SET STATISTICS IO off
SET STATISTICS TIME off

	-- B
SET STATISTICS IO ON
SET STATISTICS TIME ON

SELECT s.Id, s.StudentNumber
FROM [identity].StudentProfiles AS s
WHERE EXISTS
(
    SELECT 1
    FROM delivery.Enrollments AS e
    WHERE e.StudentId = s.Id
)

SET STATISTICS IO off
SET STATISTICS TIME off