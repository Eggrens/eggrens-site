var editItems = document.getElementById("edit-image-container");
var sortable = Sortable.create(editItems, { handle: ".image-handle" });

var deleteButtons = document.querySelectorAll(".image-delete");

for (var button of deleteButtons) {
    button.addEventListener("click", handleDelete);
}

async function handleDelete(event) {
    const filename = event.target.dataset.filename;
    const artId = event.target.dataset.art;

    if (confirm(`Are you sure you want to delete ${filename}?`)) {
        fetch(`/art/${artId}/image-delete`, {
            method: "POST",
            headers: {
                "Content-Type": "application/x-www-form-urlencoded",
            },
            body: new URLSearchParams({ filename: filename }),
            redirect: 'follow'
        })
        .then(response => {
            if (response.redirected) {
                window.location.href = response.url;
            }
        })
        .catch((error) => {
            console.log(error);
        });
    } else {
        console.log("Deletion canceled");
    }
}