-- Optional fictional demo schedules/capacities, for known HCDC demo offerings only.
-- Existing actual academic records are not changed. No fabricated assessment results.
START TRANSACTION;
INSERT INTO class_schedules(class_id,weekday,starts,ends,room)
SELECT c.id,FIELD(TRIM(SUBSTRING_INDEX(c.schedule,'|',1)),'Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'),TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(c.schedule,'|',-1),'-',1)),TRIM(SUBSTRING_INDEX(c.schedule,'-',-1)),'Demo room (not verified)'
FROM classes c JOIN staff_accounts a ON a.id=c.teacher_id
WHERE a.username IN ('teacher','demo_hcdc_teacher01','demo_hcdc_teacher02','demo_hcdc_teacher03','demo_hcdc_teacher04')
AND c.class_name IN ('DEMO101','DEMO102','DEMO103','CC 101 - DEMO A','CC 102 - DEMO A','CC 103 - DEMO A','HCI 101 - DEMO A','Acctg 101 - DEMO A','AFM 101 - DEMO A','BACC 1 - DEMO A','Comm 101 - DEMO A','Ethics 101 - DEMO A','Hist 101 - DEMO A','Math 101 - DEMO A','Hum 101 - DEMO A')
AND c.schedule REGEXP '^(Monday|Tuesday|Wednesday|Thursday|Friday|Saturday|Sunday) [|] [0-2][0-9]:[0-5][0-9] - [0-2][0-9]:[0-5][0-9]$'
AND TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(c.schedule,'|',-1),'-',1))<TRIM(SUBSTRING_INDEX(c.schedule,'-',-1))
AND NOT EXISTS(SELECT 1 FROM class_schedules sc WHERE sc.class_id=c.id);
UPDATE classes c JOIN staff_accounts a ON a.id=c.teacher_id SET c.capacity=40
WHERE c.capacity IS NULL AND a.username IN ('teacher','demo_hcdc_teacher01','demo_hcdc_teacher02','demo_hcdc_teacher03','demo_hcdc_teacher04') AND (c.class_name LIKE '% - DEMO A' OR c.class_name IN ('DEMO101','DEMO102','DEMO103')) AND (SELECT COUNT(*) FROM enrollments e WHERE e.class_id=c.id)<=40;
COMMIT;
