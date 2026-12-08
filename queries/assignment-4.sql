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



