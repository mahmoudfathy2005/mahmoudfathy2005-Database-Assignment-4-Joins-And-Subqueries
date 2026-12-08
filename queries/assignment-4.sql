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
