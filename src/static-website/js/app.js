// Simple JavaScript for AWS Learning Lab
document.addEventListener('DOMContentLoaded', function() {
    console.log('AWS Learning Lab loaded');
    
    // Add current date to footer
    const footer = document.querySelector('footer');
    const date = new Date().toLocaleDateString('en-US', {
        year: 'numeric',
        month: 'long',
        day: 'numeric'
    });
    
    const dateElement = document.createElement('p');
    dateElement.textContent = `Last updated: ${date}`;
    dateElement.style.fontSize = '0.9em';
    dateElement.style.opacity = '0.8';
    footer.appendChild(dateElement);
    
    // Add interactive cards
    const cards = document.querySelectorAll('.card');
    cards.forEach(card => {
        card.addEventListener('click', function() {
            this.style.backgroundColor = '#e3f2fd';
            setTimeout(() => {
                this.style.backgroundColor = '';
            }, 300);
        });
    });
});
