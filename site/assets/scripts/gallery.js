var galleryDiv = document.querySelector(".gallery");
var modal = document.getElementById("modal");
var modalTitle = document.getElementById("modal-title");
var modalCaption = document.getElementById("modal-caption");
var modalDate = document.getElementById("modal-date");
var modalTags = document.getElementById("modal-tags");
var modalLink = document.getElementById("modal-link");
var modalClose = document.getElementById("close");
var modalButtons = document.getElementById("modal-buttons");
var buttonPrev = document.getElementById("prev");
var buttonNext = document.getElementById("next");

// holds information for currently active carousel
var carouselImages = [];
var carouselIndex = 0;

var artworks = document.querySelectorAll(".artwork");

artworks.forEach(artwork => {
    artwork.addEventListener("click", function() {
        const art = JSON.parse(this.dataset.art);
        newModal(art);
    });
});

function newModal(art) {
    carouselImages = art.images;
    carouselIndex = 0;

    modalTitle.innerText = art.title;
    modalDate.innerText = art.date;
    modalTags.innerText = art.tags;

    if (art.images.length > 1) {
        modalButtons.style.display = "block";
    } else {
        modalButtons.style.display = "none";
    }

    updateModal();
    modal.style.display = "block";
}

function updateModal() {
    buttonPrev.disabled = carouselIndex == 0;
    buttonNext.disabled = carouselIndex == carouselImages.length-1;
    imageFile = carouselImages[carouselIndex].file
    imageCaption = carouselImages[carouselIndex].caption

    modalCaption.innerText = imageCaption;
    modalLink.setAttribute("href", `/assets/images/gallery/art/${imageFile}`);
    modalLink.innerHTML = `<img class="big" src="/assets/images/gallery/art/${imageFile}" title="${imageCaption}" />`;
}

function closeModal() {
    modal.style.display = "none";
    modalButtons.style.display = "none";
}

buttonPrev.addEventListener("click", function() {
    carouselIndex -= 1;
    updateModal();
});

buttonNext.addEventListener("click", function() {
    carouselIndex += 1;
    updateModal();
})

// close modal
modalClose.addEventListener("click", closeModal);

// clicking outside modal closes it
window.addEventListener("click", (event) => {
    if (event.target == modal) {
        closeModal();
    }
});