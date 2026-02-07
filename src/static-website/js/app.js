// AWS Learning Lab - Frontend JavaScript
document.addEventListener('DOMContentLoaded', function() {
    console.log('AWS Learning Lab website loaded');
    
    // Add current year to footer
    const currentYear = new Date().getFullYear();
    const footer = document.querySelector('footer');
    const yearElement = document.createElement('p');
    yearElement.textContent = `© ${currentYear} AWS Learning Lab Project`;
    yearElement.style.fontSize = '0.9em';
    yearElement.style.opacity = '0.7';
    footer.appendChild(yearElement);
    
    // Add interaction to skills
    const skills = document.querySelectorAll('.skill');
    skills.forEach(skill => {
        skill.addEventListener('click', function() {
            const skillName = this.textContent;
            alert(`You clicked on: ${skillName}\n\nThis skill is part of the AWS Learning Lab curriculum.`);
        });
    });
    
    // Add visit counter (local storage)
    let visitCount = localStorage.getItem('awsLabVisits') || 0;
    visitCount++;
    localStorage.setItem('awsLabVisits', visitCount);
    
    const visitCounter = document.createElement('div');
    visitCounter.className = 'visit-counter';
    visitCounter.innerHTML = `Visits: <strong>${visitCount}</strong>`;
    visitCounter.style.position = 'fixed';
    visitCounter.style.bottom = '10px';
    visitCounter.style.right = '10px';
    visitCounter.style.background = 'rgba(102, 126, 234, 0.9)';
    visitCounter.style.color = 'white';
    visitCounter.style.padding = '5px 10px';
    visitCounter.style.borderRadius = '5px';
    visitCounter.style.fontSize = '0.8em';
    document.body.appendChild(visitCounter);
});

