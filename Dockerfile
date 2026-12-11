ARG BUILDPLATFORM=linux/amd64

FROM mcr.microsoft.com/dotnet/aspnet:11.0 AS base
USER $APP_UID
WORKDIR /app
EXPOSE 5001

FROM --platform=$BUILDPLATFORM mcr.microsoft.com/dotnet/sdk:9.0 AS publish
ARG BUILD_CONFIGURATION=Release
ARG TARGETARCH
WORKDIR /src

COPY ["Miori.DiscordBot/Miori.DiscordBot.csproj", "Miori.DiscordBot/"]
COPY ["Miori.Models/Miori.Models.csproj", "Miori.Models/"]
COPY ["Miori.BackgroundService/Miori.BackgroundService.csproj", "Miori.BackgroundService/"]
COPY ["Miori.Helpers/Miori.Helpers.csproj", "Miori.Helpers/"]
COPY ["Miori.Integrations/Miori.Integrations.csproj", "Miori.Integrations/"]
COPY ["Miori.DataService/Miori.DataService.csproj", "Miori.DataService/"]
COPY ["Miori.Api/Miori.Api.csproj", "Miori.Api/"]
COPY ["Miori.BusinessService/Miori.BusinessService.csproj", "Miori.BusinessService/"]
COPY ["Miori.Caching/Miori.Caching.csproj", "Miori.Caching/"]
COPY ["Miori.AppTokenStore/Miori.AppTokenStore.csproj", "Miori.AppTokenStore/"]

RUN dotnet restore "Miori.DiscordBot/Miori.DiscordBot.csproj" ${TARGETARCH:+-a $TARGETARCH}

COPY . .
WORKDIR "/src/Miori.DiscordBot"
ARG APP_VERSION=1.0.0
ARG SOURCE_REVISION=local
RUN dotnet publish "./Miori.DiscordBot.csproj" \
    --no-restore \
    -c $BUILD_CONFIGURATION \
    ${TARGETARCH:+-a $TARGETARCH} \
    -p:Version=$APP_VERSION \
    -p:SourceRevisionId=$SOURCE_REVISION \
    -o /app/publish \
    /p:UseAppHost=false

FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "Miori.DiscordBot.dll"]
