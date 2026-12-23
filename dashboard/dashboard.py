import streamlit as st

from connect_data_warehouse import query_marts

# all data kommer från marts, när flera ligor eller säsonger väljs räknas andelarna om från antalen


@st.cache_data(ttl=600)
def load_data():
    leagues = query_marts("select * from mart_home_advantage")
    teams = query_marts("select * from mart_team_home_away")
    return leagues, teams


def layout():
    leagues, teams = load_data()

    st.title("Hemmafördel i Europas största fotbollsligor")
    st.write(
        "Hur stor är hemmafördelen i Premier League, La Liga, Serie A, Bundesliga och Ligue 1, "
        "och skiljer den sig mellan ligor och över tid? Bara spelade matcher, data från football-data.org."
    )

    cols = st.columns(2)

    with cols[0]:
        league = st.selectbox("Liga", ["Alla ligor"] + sorted(leagues["COMPETITION_NAME"].unique()))

    with cols[1]:
        season = st.selectbox("Säsong", ["Alla säsonger"] + sorted(leagues["SEASON_LABEL"].unique(), reverse=True))

    if league != "Alla ligor":
        leagues = leagues[leagues["COMPETITION_NAME"] == league]
        teams = teams[teams["COMPETITION_NAME"] == league]

    # diagrammet över tid ska visa alla säsonger, därför sparas urvalet innan säsongen filtreras
    over_time = leagues

    if season != "Alla säsonger":
        leagues = leagues[leagues["SEASON_LABEL"] == season]
        teams = teams[teams["SEASON_LABEL"] == season]

    if not leagues["IS_SEASON_FINISHED"].all():
        st.caption("Säsongen 2026/27 pågår fortfarande och har färre matcher än de hela säsongerna.")

    # nyckeltal
    matches = leagues["MATCHES"].sum()

    cols = st.columns(4)

    with cols[0]:
        st.metric("Matcher", f"{matches:,}".replace(",", " "))

    with cols[1]:
        st.metric("Hemmasegrar", f"{leagues['HOME_WINS'].sum() / matches:.1%}")

    with cols[2]:
        st.metric("Oavgjorda", f"{leagues['DRAWS'].sum() / matches:.1%}")

    with cols[3]:
        st.metric("Bortasegrar", f"{leagues['AWAY_WINS'].sum() / matches:.1%}")

    # snitten per match vägs med antalet matcher, annars räknas korta säsonger lika mycket som hela
    home_goals = (leagues["HOME_GOALS_PER_MATCH"] * leagues["MATCHES"]).sum() / matches
    away_goals = (leagues["AWAY_GOALS_PER_MATCH"] * leagues["MATCHES"]).sum() / matches
    home_points = (leagues["HOME_POINTS_PER_MATCH"] * leagues["MATCHES"]).sum() / matches
    away_points = (leagues["AWAY_POINTS_PER_MATCH"] * leagues["MATCHES"]).sum() / matches

    cols = st.columns(4)

    with cols[0]:
        st.metric("Mål per match hemma", f"{home_goals:.2f}")

    with cols[1]:
        st.metric("Mål per match borta", f"{away_goals:.2f}")

    with cols[2]:
        st.metric("Poäng per match hemma", f"{home_points:.2f}")

    with cols[3]:
        st.metric("Poäng per match borta", f"{away_points:.2f}")

    # ligor och över tid
    st.markdown("### Andel hemmasegrar per säsong")
    st.line_chart(
        over_time.pivot(index="SEASON_LABEL", columns="COMPETITION_NAME", values="HOME_WIN_PCT"),
        x_label="Säsong",
        y_label="Hemmasegrar (%)",
    )

    # lag, poängen summeras först så att flera säsonger kan räknas ihop
    st.markdown("### Lag med störst skillnad mellan hemma och borta")
    per_team = teams.groupby(["CREST_URL", "TEAM_NAME"], as_index=False)[
        ["HOME_MATCHES", "HOME_POINTS", "AWAY_MATCHES", "AWAY_POINTS"]
    ].sum()
    per_team["HOME_PPM"] = per_team["HOME_POINTS"] / per_team["HOME_MATCHES"]
    per_team["AWAY_PPM"] = per_team["AWAY_POINTS"] / per_team["AWAY_MATCHES"]
    per_team["DIFF"] = per_team["HOME_PPM"] - per_team["AWAY_PPM"]

    # lag med få matcher, till exempel nyuppflyttade, tas bort eftersom några enstaka matcher ger stora utslag
    per_team = per_team[per_team["HOME_MATCHES"] >= per_team["HOME_MATCHES"].max() / 2]
    st.caption("Bara lag som har spelat minst hälften så många hemmamatcher som laget med flest i urvalet.")

    st.dataframe(
        per_team.sort_values("DIFF", ascending=False)[
            ["CREST_URL", "TEAM_NAME", "HOME_MATCHES", "AWAY_MATCHES", "HOME_PPM", "AWAY_PPM", "DIFF"]
        ],
        column_config={
            "CREST_URL": st.column_config.ImageColumn(""),
            "TEAM_NAME": "Lag",
            "HOME_MATCHES": "Matcher hemma",
            "AWAY_MATCHES": "Matcher borta",
            "HOME_PPM": st.column_config.NumberColumn("Poäng/match hemma", format="%.2f"),
            "AWAY_PPM": st.column_config.NumberColumn("Poäng/match borta", format="%.2f"),
            "DIFF": st.column_config.NumberColumn("Skillnad", format="%+.2f"),
        },
        hide_index=True,
    )


if __name__ == "__main__":
    layout()