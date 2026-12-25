pipeline {
  agent any
  environment {
    ACCOUNT = 'YOUR_ACCOUNT_ID'
    REGION  = 'us-east-2'
    REGISTRY = "${ACCOUNT}.dkr.ecr.${REGION}.amazonaws.com"
    IMAGE   = "${REGISTRY}/clothbank:${BUILD_NUMBER}"
  }
  stages {
    stage('CheckOut') { steps { checkout scm } }
    stage('CQA') { steps { withSonarQubeEnv('sonar') { sh 'sonar-scanner -Dsonar.projectKey=clothbank -Dsonar.sources=. -Dsonar.exclusions=terraform/**' } } }
    stage('QualityGate') { steps { timeout(time: 5, unit: 'MINUTES') { waitForQualityGate abortPipeline: true } } }
    stage('Build Image') { steps { sh 'docker build -t $IMAGE .' } }
    stage('Trivy') { steps { sh 'trivy image --severity HIGH,CRITICAL --ignore-unfixed --exit-code 1 $IMAGE' } }
    stage('Push') {
      steps {
        sh 'aws ecr get-login-password --region $REGION | docker login -u AWS --password-stdin $REGISTRY'
        sh 'docker push $IMAGE'
      }
    }
    stage('Update manifests') {
      steps {
        withCredentials([usernamePassword(credentialsId: 'github-creds', usernameVariable: 'GU', passwordVariable: 'GT')]) {
          sh '''
            rm -rf infra && git clone https://$GU:$GT@github.com/Anjali0897/cloth-bank-gitops.git infra
            cd infra
            sed -i "s#image: .*#image: $IMAGE#" deployment.yml
            git config user.email ci@jenkins && git config user.name jenkins
            git commit -am "ci: release $BUILD_NUMBER" && git push
          '''
        }
      }
    }
  }
}
