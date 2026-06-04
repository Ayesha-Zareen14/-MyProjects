Select *
From projectportfolio..CovidDeaths$_xlnm#_FilterDatabase
Where continent is not null
order by 3,4


--Select *
--From projectportfolio..
--order by 3,4

--Select Data that we are going to be using

Select Location,date,total_cases,new_cases,total_deaths,population
From projectportfolio..CovidDeaths$
Where continent is not null
order by 1,2

--Looking at total cases vs Total Deaths
--Shows likelihood of dying if you contract covid in your country

Select Location,date,total_cases,total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
From projectportfolio..CovidDeaths$
Where continent is not null
and location like '%India%'
order by 1,2

--Looking at the total cases vs population
--Shows what percentage of population got covid
Select Location,date,Population,total_cases, (total_deaths/population)*100 as PercentPopulationInfected
From projectportfolio..CovidDeaths$
Where continent is not null
--Where location like '%states%'
order by 1,2

--Looking at countries with highest infection rate compared to population

Select Location,Population,Max(total_cases) as HighestInfectionCount, Max(total_cases/population)*100 as PercentPopulationInfected
From projectportfolio..CovidDeaths$_xlnm#_FilterDatabase
Where continent is not null
Group by Location,Population
order by PercentPopulationInfected desc

--Showing Countries with highest Death Count per population


Select Location, MAX(cast(Total_deaths as int)) as TotalDeathCount
From projectportfolio..CovidDeaths$_xlnm#_FilterDatabase
Where continent is not null
Group by Location
order by TotalDeathCount desc

--LET'S BREAK THINGS DOWN BY CONTINENT

Select continent, MAX(cast(Total_deaths as int)) as TotalDeathCount
From projectportfolio..CovidDeaths$_xlnm#_FilterDatabase
Where continent is  not null
Group by continent
order by TotalDeathCount desc


--Showing continents with highest death count per population
Select continent, MAX(cast(Total_deaths as int)) as TotalDeathCount
From projectportfolio..CovidDeaths$_xlnm#_FilterDatabase
Where continent is  not null
Group by continent
order by TotalDeathCount desc



--GLOBAL NUMBERS

Select SUM(new_cases) as total_cases, SUM(cast(new_deaths as int)) as total_deaths, SUM(cast(new_deaths as int))/SUM(New_Cases)*100 as DeathPercentage
From projectportfolio..CovidDeaths$
--Where location like '%states'
where continent is not null
--Group By date
order by 1,2
--Looking at Total Population vs Vaccinations

Select dea.continent, dea.location,dea.date,dea.population,vac.new_vaccinations
, SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.Location Order by dea.location,dea.Date) as RollingPeopleVaccinated

From projectportfolio..CovidDeaths$  dea
Join projectportfolio..CovidVaccinations$ vac
  On dea.location = vac.location
  and dea.date = vac.date
where dea.continent is not null
order by 2,3

--USE CTE
With PopvsVac(Continent,Location,Date,Population,New_Vaccinations,RollingPeopleVaccinated)
as
(
Select dea.continent, dea.location,dea.date,dea.population,vac.new_vaccinations
, SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.Location Order by dea.location,dea.Date) as RollingPeopleVaccinated

From projectportfolio..CovidDeaths$  dea
Join projectportfolio..CovidVaccinations$ vac
  On dea.location = vac.location
  and dea.date = vac.date
where dea.continent is not null
)
Select *, (RollingPeopleVaccinated/Population)*100
From PopvsVac

--TEMP TABLE

Create Table #PercentPopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_Vaccinations numeric,
RollingPeopleVaccinated numeric
)

Insert into #PercentPopulationVaccinated
Select dea.continent, dea.location,dea.date,dea.population,vac.new_vaccinations
, SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.Location Order by dea.location,dea.Date) as RollingPeopleVaccinated

From projectportfolio..CovidDeaths$  dea
Join projectportfolio..CovidVaccinations$ vac
  On dea.location = vac.location
  and dea.date = vac.date
where dea.continent is not null

Select *, (RollingPeopleVaccinated/Population)*100
From #PercentPopulationVaccinated

---Creating view to store data for later visualization

Create View PercentagePopulationVaccinated as
Select dea.continent, dea.location,dea.date,dea.population,vac.new_vaccinations
, SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.Location Order by dea.location,dea.Date) as RollingPeopleVaccinated

From projectportfolio..CovidDeaths$  dea
Join projectportfolio..CovidVaccinations$ vac
  On dea.location = vac.location
  and dea.date = vac.date
where dea.continent is not null

Select *
From PercentagePopulationVaccinated

