var icons = document.querySelectorAll(".icon");
var lastIconClicked;
var selectedName = document.getElementById("name");
var selectedSpecies = document.getElementById("species");
var selectedPronouns = document.getElementById("pronouns");
var selectedGender = document.getElementById("gender");
var selectedAge = document.getElementById("age");
var selectedHeight = document.getElementById("height");
var selectedSmell = document.getElementById("smell");
var selectedBio = document.getElementById("bio");
var selectedPortrait = document.getElementById("portrait");
var selectedFlags = document.getElementById("character-flags");
var selectedDisplayIcon = document.getElementById("display-icon");

icons.forEach(icon => {
    icon.addEventListener("click", function() {
        if (lastIconClicked) {
            lastIconClicked.src = `/assets/images/characters/icons/${lastIconClicked.getAttribute("name")}.png`;
        }

        const oc = JSON.parse(this.dataset.oc);

        selectedName.innerHTML = oc.name;
        selectedName.style.color = oc.colour;
        selectedName.style.webkitTextStrokeColor = oc.stroke;

        selectedPortrait.src = `/assets/images/characters/portraits/${oc.short}.jpg`;
        selectedPortrait.setAttribute("alt", oc.name);
        selectedPortrait.setAttribute("title", oc.name);
        selectedDisplayIcon.src = `/assets/images/characters/icons/${oc.short}.png`;
        selectedDisplayIcon.setAttribute("alt", oc.short);
        selectedDisplayIcon.setAttribute("title", oc.short);
        selectedFlags.innerHTML = "";

        for (const flag of oc.flags) {
            var li = document.createElement("li");
            li.innerHTML = `<img class="flag" src="/assets/images/characters/flags/${flag}-flag.png" alt="${flag}" title="${flag}">`;
            selectedFlags.append(li);
        }

        selectedSpecies.innerHTML = oc.species;
        selectedPronouns.innerHTML = oc.pronouns;
        selectedGender.innerHTML = oc.gender;
        selectedAge.innerHTML = oc.age;
        selectedHeight.innerHTML = oc.height;
        selectedSmell.innerHTML = oc.smell;
        selectedBio.innerHTML = oc.bio;
        this.src = `/assets/images/characters/icons/${oc.short}-rotate.gif`;
        lastIconClicked = this;
    });
});