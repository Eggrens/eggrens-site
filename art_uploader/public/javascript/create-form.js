var fileInput = document.getElementById("file");
var imageContainer = document.querySelector(".image-container");

var sortable = Sortable.create(imageContainer, { handle: ".image-handle" });

const fileTypes = ["image/png", "image/webp"];

fileInput.style.opacity = 0;

fileInput.addEventListener("change", updateImages);

function updateImages() {
    while (imageContainer.firstChild) {
        imageContainer.removeChild(imageContainer.firstChild);
    }

    const files = fileInput.files;
    if (files.length == 0) {
        const p = document.createElement("p");
        p.textContent = "No images selected."
        imageContainer.appendChild(p);
    } else {
        for (const file of files) {
            const item = document.createElement("div");
            item.className = "image-container-item";

            // if file is valid image type, add field for it, else don't
            if (fileTypes.includes(file.type)) {
                const handle = document.createElement("span");
                handle.textContent = "::";
                handle.className = "image-handle";
                const div = document.createElement("div");
                div.className = "image-field";
                const image = document.createElement("img");
                image.className = "art-image";
                image.src = URL.createObjectURL(file);
                image.alt = image.title = file.name;
                div.appendChild(image);
                div.appendChild(document.createTextNode(file.name));

                const formField = document.createElement("div");
                formField.className = "form-field";
                let fields = `
                    <input name="images[][name]" type="hidden" value="${file.name}">
                    <input name="images[][type]" type="hidden" value="${file.type}">
                    <label for="images[][caption]">Caption:</label>
                    <input name="images[][caption]" type="text">
                `;
                formField.innerHTML = fields;

                item.appendChild(handle);
                item.appendChild(div);
                item.appendChild(formField);
            } else {
                item.innerText = `${file.name} is not a valid image (png, webp).`
            }

            imageContainer.appendChild(item);
        }
    }
}