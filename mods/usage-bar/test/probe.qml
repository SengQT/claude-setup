        Timer {
            interval: 1300; running: true
            function all(item) { let out = [item]; for (const c of item.children) out = out.concat(all(c)); return out }
            onTriggered: {
                const items = all(team)
                console.log("sees", team.chat.project, team.agents.length, "moves", team.frame > 2, "bars", items.filter(i => i.percentText !== undefined).map(i => i.percentText).join(" "))
                for (const label of ["/council", "Shop", "Call", "✓"]) items.find(i => i.label === label).press()
                items.find(i => i.who === "Scout").press()
                items.find(i => i.who === "Dot").press()
            }
        }
