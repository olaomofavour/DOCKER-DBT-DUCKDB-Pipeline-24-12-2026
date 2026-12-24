select 
    job_location AS location,
    count(*) AS posting
from {{ ref ('Job_posting') }}
Group by location
order by posting desc
limit 10