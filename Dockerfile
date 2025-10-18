# Use ASP.NET runtime as base
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS base
WORKDIR /app
EXPOSE 8080
ENV ASPNETCORE_URLS=http://+:8080

# Build stage
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

# ✅ Copy everything instead of a single csproj — avoids path issues on Cloud Build
COPY . .

# Find the csproj dynamically (assuming single project in solution)
RUN dotnet restore "./Registration_Verto/Registration_Verto.csproj"

WORKDIR "/src/Registration_Verto"
RUN dotnet build "Registration_Verto.csproj" -c Release -o /app/build

# Publish stage
FROM build AS publish
RUN dotnet publish "Registration_Verto.csproj" -c Release -o /app/publish /p:UseAppHost=false

# Final runtime image
FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "Registration_Verto.dll"]
