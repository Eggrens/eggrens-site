var uploadButton = document.getElementById("upload-gallery");

uploadButton.addEventListener("click", handleUpload);

async function handleUpload() {
    try {
        const response = await fetch("/upload-gallery", { redirect: "follow" })

        if (!response.ok) {
            throw new Error(`Response status: ${response.status}`);
        }

        console.log(response);

        if (response.redirected) {
            window.location.href = response.url;
        }
    } catch (error) {
        console.error(error.message);
    }
}