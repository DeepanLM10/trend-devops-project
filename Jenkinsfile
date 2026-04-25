pipeline {
    agent any

    environment {
        DOCKERHUB_CREDENTIALS = credentials('dockerhub-credentials')
        DOCKERHUB_USERNAME    = 'deepanlm10'
        IMAGE_NAME            = 'trend-app'
        IMAGE_TAG             = "${BUILD_NUMBER}"

        EKS_CLUSTER_NAME      = 'trend-eks-cluster'
        AWS_REGION            = 'ap-south-1'
        K8S_NAMESPACE         = 'trend'
    }

    triggers {
        githubPush()
    }

    stages {
        stage('Checkout') {
            steps {
                echo 'Cloning repository...'
                git branch: 'main',
                    url: 'https://github.com/DeepanLM10/trend-devops-project.git'
            }
        }

        stage('Build Docker Image') {
            steps {
                echo 'Building Docker image...'
                sh """
                    docker build -t ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:${IMAGE_TAG} .
                    docker tag ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:${IMAGE_TAG} ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:latest
                """
            }
        }

        stage('Health Check') {
            steps {
                echo 'Running container health check...'
                sh """
                    docker rm -f trend-test || true

                    docker run -d --name trend-test -p 3000:3000 ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:${IMAGE_TAG}

                    sleep 8

                    curl -f http://localhost:3000/health

                    docker stop trend-test
                    docker rm trend-test
                """
            }
        }

        stage('Push to DockerHub') {
            steps {
                echo 'Pushing Docker image to DockerHub...'
                sh """
                    echo "${DOCKERHUB_CREDENTIALS_PSW}" | docker login -u "${DOCKERHUB_CREDENTIALS_USR}" --password-stdin

                    docker push ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:${IMAGE_TAG}
                    docker push ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:latest
                """
            }
        }

        stage('Configure EKS') {
            steps {
                echo 'Updating kubeconfig...'
                sh """
                    aws eks update-kubeconfig --region ${AWS_REGION} --name ${EKS_CLUSTER_NAME}
                """
            }
        }

        stage('Deploy to Kubernetes') {
            steps {
                echo 'Deploying application to EKS...'
                sh """
                    kubectl apply -f k8s/namespace.yaml

                    sed -i "s|image: .*trend-app.*|image: ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:${IMAGE_TAG}|g" k8s/deployment.yaml

                    kubectl apply -f k8s/deployment.yaml
                    kubectl apply -f k8s/service.yaml

                    kubectl rollout status deployment/trend-deployment -n ${K8S_NAMESPACE} --timeout=180s
                """
            }
        }

        stage('Print LoadBalancer URL') {
            steps {
                echo 'Fetching LoadBalancer URL...'
                sh """
                    kubectl get svc trend-service -n ${K8S_NAMESPACE}

                    echo "Application URL:"
                    kubectl get svc trend-service -n ${K8S_NAMESPACE} -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'
                    echo ""
                """
            }
        }
    }

    post {
        success {
            echo 'Pipeline completed successfully!'
        }

        failure {
            echo 'Pipeline failed. Check Jenkins logs.'
        }

        always {
            sh """
                docker rm -f trend-test || true
                docker logout || true
            """
        }
    }
}
