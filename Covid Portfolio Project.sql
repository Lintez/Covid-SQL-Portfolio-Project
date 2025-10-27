Select *
From CovidDeaths
Where continent is not null 
order by 3,4

Select Location, date, total_cases, new_cases, total_deaths, population
From CovidDeaths
Where continent is not null 
order by 1,2

-- Total Cases vs Total Deaths
-- Shows likelihood of dying if you contract covid in your country

Select Location, date, CAST(total_cases AS FLOAT) AS total_cases,  CAST(total_deaths AS FLOAT) AS total_deaths, (CAST(total_deaths AS FLOAT) / CAST(total_cases AS FLOAT)) * 100 AS DeathPercentage
From CovidDeaths
--Where location like '%Kenya%'
and continent is not null 
order by 1,2

-- Total Cases vs Population
-- Shows what percentage of population infected with Covid

Select Location, date, CAST(Population AS FLOAT)AS Population, CAST(total_cases AS FLOAT) AS total_cases, (CAST(total_cases AS FLOAT)/CAST(Population AS FLOAT))*100 as PercentPopulationInfected
From CovidDeaths
Where location like '%states%'
order by 2

-- Countries with Highest Infection Rate compared to Population

Select Location, CAST(Population AS FLOAT)AS Population, MAX(CAST(total_cases AS FLOAT)) as HighestInfectionCount,  (MAX(CAST(total_cases AS FLOAT))/CAST(Population AS FLOAT))*100 as PercentPopulationInfected
From CovidDeaths
--Where location = 'Kenya'
Group by Location, Population
order by PercentPopulationInfected desc


-- Countries with Highest Death Count per Population

Select Location, MAX(cast(Total_deaths as int)) as TotalDeathCount
From CovidDeaths
--Where location like '%states%'
Where continent is not null 
Group by Location
order by TotalDeathCount desc

-- Showing contintents with the highest death count per population

Select continent, MAX(cast(Total_deaths as int)) as TotalDeathCount
From CovidDeaths
--Where location like '%states%'
Where continent is not null 
Group by continent
order by TotalDeathCount desc

-- GLOBAL NUMBERS

Select SUM(CAST(new_cases AS INT)) as total_cases, SUM(cast(new_deaths as int)) as total_deaths, SUM(cast(new_deaths as int))/SUM(CAST(new_cases AS INT))*100 as DeathPercentage
From CovidDeaths
where continent is not null 
--Group By date
order by 1,2

-- Total Population vs Vaccinations
-- Shows Percentage of Population that has recieved at least one Covid Vaccine

Select CovidDeaths.continent, CovidDeaths.location, CovidDeaths.date, CovidDeaths.population, CovidVaccinations .new_vaccinations
,SUM(CONVERT(int, CovidVaccinations.new_vaccinations)) OVER (PARTITION BY CovidDeaths.Location ORDER BY CovidDeaths.Date)  AS RollingPeopleVaccinated

From CovidDeaths 
Join CovidVaccinations 
	On CovidDeaths .location = CovidVaccinations.location
	and CovidDeaths .date = CovidVaccinations.date
where CovidDeaths.continent is not null 
--order by 2,3

With PopvsVac (Continent, Location, Date, Population, New_Vaccinations, RollingPeopleVaccinated)
as
(
SELECT dea.continent,dea.location, dea.date, dea.population,vac.new_vaccinations,SUM(CAST(vac.new_vaccinations AS FLOAT)) OVER (PARTITION BY dea.location ORDER BY dea.date) AS RollingPeopleVaccinated
From CovidDeaths dea
Join CovidVaccinations vac
	On dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null 
--order by 2,3
)
Select *, (RollingPeopleVaccinated/Population)*100
From PopvsVac

-- Using Temp Table to perform Calculation on Partition By in previous query

DROP Table if exists #PercentPopulationVaccinated
Create Table #PercentPopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_vaccinations numeric,
RollingPeopleVaccinated numeric
)

Insert into #PercentPopulationVaccinated
SELECT dea.continent,dea.location,dea.date,CAST(dea.population AS FLOAT),CAST(vac.new_vaccinations AS FLOAT),SUM(CAST(vac.new_vaccinations AS FLOAT))OVER (PARTITION BY dea.location ORDER BY dea.date) AS RollingPeopleVaccinated
From CovidDeaths dea
Join CovidVaccinations vac
	On dea.location = vac.location
	and dea.date = vac.date
--where dea.continent is not null 
--order by 2,3

Select *, (RollingPeopleVaccinated/Population)*100
From #PercentPopulationVaccinated

-- Creating View to store data for later visualizations


Create View PercentPopulationVaccinated as
SELECT dea.continent,dea.location, dea.date,CAST(dea.population AS FLOAT) AS population,CAST(vac.new_vaccinations AS FLOAT) AS new_vaccinations,SUM(CAST(vac.new_vaccinations AS FLOAT))  OVER (PARTITION BY dea.location ORDER BY dea.date) AS RollingPeopleVaccinated
From CovidDeaths dea
Join CovidVaccinations vac
	On dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null



